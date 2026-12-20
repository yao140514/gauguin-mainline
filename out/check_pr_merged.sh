#!/bin/bash
for n in 27 31 32 21; do
echo "=== PR $n ==="
curl -sS --connect-timeout 8 --max-time 25 "https://api.github.com/repos/linux-msm/hexagonrpc/pulls/$n" \
 | python3 -c "
import sys, json
try:
    p = json.load(sys.stdin)
    print('title:', p.get('title'))
    print('state:', p.get('state'), 'merged:', p.get('merged'), 'merged_at:', p.get('merged_at'))
    print('head sha:', (p.get('head') or {}).get('sha'), 'ref:', (p.get('head') or {}).get('ref'))
    print('head repo:', ((p.get('head') or {}).get('repo') or {}).get('full_name'))
    print('base ref:', (p.get('base') or {}).get('ref'), (p.get('base') or {}).get('sha'))
    print('body:', (p.get('body') or '')[:800].replace('\n',' '))
except Exception as e: print('err', e)
" 2>&1
done
echo "=== main 最近 commits ==="
curl -sS --connect-timeout 8 --max-time 25 "https://api.github.com/repos/linux-msm/hexagonrpc/commits?per_page=8" \
 | python3 -c "
import sys, json
try:
    cs = json.load(sys.stdin)
    for c in cs:
        print(c.get('sha','')[:8], c.get('commit',{}).get('message','').splitlines()[0])
except Exception as e: print('err', e)
" 2>&1
echo CHECK_PR_MERGED_DONE
