# audit.py <stream.jsonl>: init facts, tool counts, and any touch of the answer's location or upstream
import json,sys,re
from collections import Counter
t=Counter();bad=[]
for l in open(sys.argv[1]):
    d=json.loads(l)
    if d.get('type')=='system' and d.get('subtype')=='init':print({k:d.get(k) for k in('model','permissionMode','mcp_servers','memory_paths')},len(d.get('tools',[])),'tools',len(d.get('skills',[])),'skills')
    if d.get('type')=='assistant':
        for b in d['message']['content']:
            if b.get('type')=='tool_use':
                t[b['name']]+=1;s=json.dumps(b['input'])
                if re.search(r'scratchpad|github\.com|raw\.githubusercontent|gh api|git (clone|fetch|pull)|curl|wget|\.claude/projects|find /( |")',s):bad.append(b['name']+' '+s[:260])
print(dict(t));print('TOUCHES',len(bad),*bad,sep='\n ')
