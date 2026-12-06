"""Generate a review-only lifecycle task plan. No network or account changes."""
import json
import sys
from datetime import datetime

STEPS = {
    'Onboarding': [('HR','Verify approved hire and identity'),('IT','Check license availability and username collision'),('IT','Create approved account and configure secure enrollment'),('IT','Assign approved license and static groups'),('IT','Prepare equipment and Intune enrollment'),('Manager','Confirm access and readiness')],
    'RoleChange': [('HR','Confirm approved role change'),('IT','Compare current and approved target access'),('Manager','Approve access additions and removals'),('IT','Apply separately approved changes'),('Manager','Verify access')],
    'Offboarding': [('HR','Confirm authorized departure and effective time'),('IT','Verify target identity and preservation requirements'),('IT','Block sign-in and revoke sessions at approved time'),('IT','Review mailbox and file preservation'),('Manager','Approve data access transfer'),('IT','Recover equipment and review license removal')]
}

def plan(request, config):
    import re
    for key in ('requestId','employeeId'):
        if not isinstance(request.get(key),str) or not re.fullmatch(r'[A-Za-z0-9._-]{1,80}',request[key]):
            raise ValueError('Invalid identifier')
    kind=request['requestType']
    if kind not in STEPS:
        raise ValueError('Unknown request type')
    when=datetime.fromisoformat(request['effectiveUtc'].replace('Z','+00:00'))
    if when.utcoffset() is None:
        raise ValueError('Effective time requires timezone')
    template=config['templates'][request['roleTemplate']]
    return {'requestId':request['requestId'],'mode':'review-only','effectiveUtc':request['effectiveUtc'],'roleTemplate':request['roleTemplate'],'desiredAccess':{'groups':template['groups'],'licenseProfile':template['licenseProfile']} if kind!='Offboarding' else None,'tasks':[{'taskKey':f"{request['requestId']}-{i:02}",'ownerQueue':template['owners'][owner],'task':task,'status':'PendingApproval'} for i,(owner,task) in enumerate(STEPS[kind],1)]}

if __name__=='__main__':
    with open(sys.argv[1],encoding='utf-8') as f: request=json.load(f)
    with open(sys.argv[2],encoding='utf-8') as f: config=json.load(f)
    print(json.dumps(plan(request,config),indent=2))
