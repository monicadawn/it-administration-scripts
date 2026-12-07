"""Offline, review-only employee lifecycle preview. No tenant or ticket writes."""
import json
import sys
from datetime import datetime
from uuid import UUID

def preview(r,c):
    kind=r['requestType']
    e=r['employee']
    if kind not in ('Onboarding','Offboarding'):
        raise ValueError('Unsupported request type')
    if not str(r.get('requestId','')).strip() or not str(e.get('employeeId','')).strip():
        raise ValueError('Request and employee IDs required')
    when=datetime.fromisoformat(r['effectiveUtc'].replace('Z','+00:00'))
    if when.utcoffset() is None:
        raise ValueError('Timezone required')
    steps=[]
    def add(category,action,details=None):
        steps.append(dict(stepKey=f'{r["requestId"]}-{len(steps)+1:02}',category=category,action=action,details=details,status='PendingApproval'))
    if kind=='Onboarding':
        for k in ('firstName','lastName','displayName','jobTitle','department','managerUpn','userPrincipalName','usageLocation'):
            if not isinstance(e.get(k),str) or not e[k].strip():
                raise ValueError('Missing '+k)
        template=c['templates'][r['roleTemplate']]
        o=r.get('overrides',{})
        additions=set(o.get('addGroups',[])); removals=set(o.get('removeGroups',[]))
        if additions & removals: raise ValueError('Conflicting group overrides')
        groups=(set(template['groupKeys']) | additions)-removals
        license=o.get('licenseProfile') or template['licenseProfile']
        if not groups <= set(c['allowedGroupKeys']) or license not in c['allowedLicenseProfiles']:
            raise ValueError('Group or license not approved in catalog')
        add('access','Verify identity and create approved account',e)
        add('access','Assign approved groups and license',dict(groups=sorted(groups),licenseProfile=license))
        mailbox_rows=r.get('mailboxes',[])
    else:
        UUID(e['targetObjectId'])
        if r.get('preservation')!='PreserveAndReview':
            raise ValueError('Preservation review required')
        add('access','Verify target and revoke access at approved time',e['targetObjectId'])
        add('email','Preserve mailbox and files; review conversion and license release')
        mailbox_rows=r.get('mailboxRemovals',[])
    seen=set()
    for m in mailbox_rows:
        address=m['mailbox'].casefold()
        if address in seen or address not in {x.casefold() for x in c['allowedMailboxes']}:
            raise ValueError('Unknown or duplicate mailbox')
        seen.add(address)
        rights={k:m.get(k,False) for k in ('fullAccess','sendAs','sendOnBehalf','autoMapping')}
        if any(type(v) is not bool for v in rights.values()):
            raise ValueError('Mailbox rights must be boolean')
        if rights['autoMapping'] and not rights['fullAccess']:
            raise ValueError('AutoMapping requires Full Access')
        if rights['sendAs'] and rights['sendOnBehalf']:
            raise ValueError('Choose one sending permission')
        if not any(rights[k] for k in ('fullAccess','sendAs','sendOnBehalf')):
            raise ValueError('Select at least one mailbox right')
        add('access','Review and grant mailbox rights' if kind=='Onboarding' else 'Review and remove listed direct mailbox rights',dict(mailbox=address,**rights))
    add('device','Prepare equipment' if kind=='Onboarding' else 'Recover equipment',r.get('equipment',[]))
    add('other','Verify and document completion')
    return dict(requestId=r['requestId'],mode='review-only',effectiveUtc=r['effectiveUtc'],tasks=steps)

if __name__=='__main__':
    with open(sys.argv[1],encoding='utf-8') as f: r=json.load(f)
    with open(sys.argv[2],encoding='utf-8') as f: c=json.load(f)
    print(json.dumps(preview(r,c),indent=2))
