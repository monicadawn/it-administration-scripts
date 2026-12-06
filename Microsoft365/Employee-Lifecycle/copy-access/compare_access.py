"""Review-only comparison of a reference employee's access. Never grants permissions."""
import argparse
import json
from pathlib import Path

RIGHTS = ('fullAccess', 'sendAs', 'sendOnBehalf')

def keyed(rows, label):
    result = {}
    for row in rows:
        key = row['key']
        if not isinstance(key, str) or not key.strip() or key in result:
            raise ValueError('Invalid or duplicate ' + label + ' key')
        result[key] = row
    return result

def compare(source, policy):
    allowed_groups = set(policy['allowedGroupKeys'])
    allowed_licenses = set(policy['allowedLicenseProfiles'])
    allowed_mailboxes = policy['allowedMailboxRights']
    candidates, excluded = [], []
    for key, row in sorted(keyed(source['groups'], 'group').items()):
        eligible = (key in allowed_groups and row.get('membership') == 'Direct'
                    and row.get('kind') in ('Security', 'Microsoft365')
                    and row.get('roleAssignable') is False
                    and row.get('dynamic') is False
                    and row.get('synced') is False
                    and row.get('privileged') is False)
        item = dict(type='group', key=key)
        (candidates if eligible else excluded).append(dict(item, reason='Approved static direct group' if eligible else 'Not eligible for routine copying'))
    for key, row in sorted(keyed(source['licenses'], 'license').items()):
        eligible = key in allowed_licenses and row.get('assignment') == 'Direct'
        (candidates if eligible else excluded).append(dict(type='license', key=key, reason='Approved direct license profile' if eligible else 'Review inherited or unapproved license separately'))
    for key, row in sorted(keyed(source['mailboxes'], 'mailbox').items()):
        for right in RIGHTS:
            if row.get(right) is not True:
                continue
            eligible = (row.get('assignment') == 'Direct' and row.get('sharedMailbox') is True
                        and row.get('sensitive') is False and right in allowed_mailboxes.get(key, []))
            (candidates if eligible else excluded).append(dict(type='mailbox', key=key, right=right, reason='Approved direct mailbox right' if eligible else 'Not eligible for routine copying'))
    for role in source.get('directoryRoles', []):
        excluded.append(dict(type='directoryRole', key=role, reason='Never copy administrative roles'))
    return dict(mode='review-only', referenceId=source['referenceId'],
                candidates=[dict(item, selected=False) for item in candidates], excluded=excluded,
                warnings=['No permissions have been granted.', 'Review license capacity, target role, data access and current access before execution.', 'Mailbox automapping is not inferred.'])

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('source'); p.add_argument('policy')
    args=p.parse_args()
    print(json.dumps(compare(json.loads(Path(args.source).read_text(encoding='utf-8-sig')),
                             json.loads(Path(args.policy).read_text(encoding='utf-8-sig'))),indent=2))

if __name__=='__main__': main()
