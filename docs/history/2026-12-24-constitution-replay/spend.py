import json,sys,re
from collections import Counter,defaultdict
# usage repeated per content block: dedupe by message id. Prices are ratios only (in=1, cache write 1h=2/5m=1.25, read=.1, out=5)
for p in sys.argv[1:]:
    m={};who={};ctx0=None;cmds=[]
    for l in open(p):
        try:e=json.loads(l)
        except: continue
        if e.get('type')=='assistant':
            a=e['message'];m[a['id']]=a['usage'];who[a['id']]=bool(e.get('parent_tool_use_id'))
            for c in a['content']:
                if c['type']=='tool_use':cmds.append((bool(e.get('parent_tool_use_id')),c['name'],json.dumps(c['input'])))
        if e.get('type')=='result':r=e
    t=defaultdict(float)
    for i,u in m.items():
        cc=u.get('cache_creation') or {}
        w=cc.get('ephemeral_1h_input_tokens',0)*2+cc.get('ephemeral_5m_input_tokens',0)*1.25
        t[who[i]]+=u['input_tokens']+w+u['cache_read_input_tokens']*.1
    ids=[i for i in m if not who[i]]
    u=m[ids[0]];first=u['input_tokens']+u['cache_read_input_tokens']+u['cache_creation_input_tokens']
    u=m[ids[-1]];last=u['input_tokens']+u['cache_read_input_tokens']+u['cache_creation_input_tokens']
    U=r['usage']
    print(p.split('/')[-2],'cost %.2f'%r['total_cost_usd'],'main msgs',len(ids),'sub msgs',len(m)-len(ids),'ctx first/last',first,last,'input-weight main/sub %d/%d'%(t[False],t[True]),'models',{k:round(v['costUSD'],2) for k,v in r['modelUsage'].items()},'out',U['output_tokens'],{k:v['outputTokens'] for k,v in r['modelUsage'].items()})
    for n,rx in [('ladder.sh',r'ladder\.sh'),('gradlew',r'gradlew'),('docs/LEDGER',r'LEDGER'),('PROTOCOLS|RUNBOOK',r'PROTOCOLS|RUNBOOK'),('STATE',r'STATE\.md')]:
        print('   ',n,sum(bool(re.search(rx,c[2])) for c in cmds),end='')
    print()
