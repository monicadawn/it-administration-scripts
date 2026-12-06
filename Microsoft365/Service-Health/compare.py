"""Compare complete service-health snapshots. No network or tenant writes."""
import json
import sys

def index(rows):
    if not isinstance(rows,list):
        raise ValueError('Expected an array of incidents')
    result={}
    for row in rows:
        key=row['id']
        if not isinstance(key,str) or not key.strip() or key in result or type(row['isResolved']) is not bool:
            raise ValueError('Invalid incident record')
        result[key]=row
    return result

def compare(previous,current):
    old,new=index(previous),index(current)
    events=[]
    for key,row in sorted(new.items()):
        before=old.get(key)
        if before is None:
            if row['isResolved']:
                continue
            kind='new'
        elif not before['isResolved'] and row['isResolved']:
            kind='resolved'
        elif before['isResolved'] and not row['isResolved']:
            kind='reopened'
        elif row['isResolved']:
            continue
        elif any(before.get(k)!=row.get(k) for k in ('status','title','lastModifiedDateTime')):
            kind='updated'
        else:
            continue
        events.append(dict(event=kind,**row))
    return {'events':events,'missingPreviouslyOpen':[k for k,v in old.items() if k not in new and not v['isResolved']]}

if __name__=='__main__':
    def read(path):
        with open(path,encoding='utf-8-sig') as f: return json.load(f)
    print(json.dumps(compare(read(sys.argv[1]),read(sys.argv[2])),indent=2))
