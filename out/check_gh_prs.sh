#!/bin/bash
echo "=== PR 列表 ==="
curl -sS --connect-timeout 8 --max-time 30 "https://api.github.com/repos/linux-msm/hexagonrpc/pulls?state=all&per_page=30" \
 | python3 -c "
import sys, json
try:
    ps = json.load(sys.stdin)
    for p in ps:
        print(p.get('number'), p.get('state'), p.get('title'), p.get('head',{}).get('sha','')[:8] if p.get('head') else '')
except Exception as e: print('err', e)
" 2>&1 | head -30
echo "=== PR 27 详情 ==="
curl -sS --connect-timeout 8 --max-time 30 "https://api.github.com/repos/linux-msm/hexagonrpc/pulls/27" \
 | python3 -c "
import sys, json
try:
    p = json.load(sys.stdin)
    print('title:', p.get('title')); print('state:', p.get('state')); print('mergeable_state:', p.get('mergeable_state'))
    print('head sha:', (p.get('head') or {}).get('sha')); print('head label:', (p.get('head') or {}).get('label'))
    print('base:', (p.get('base') or {}).get('label'), (p.get('base') or {}).get('sha'))
    print('body:\n', (p.get('body') or '')[:2500])
except Exception as e: print('err', e)
" 2>&1 | head -60
echo GH_PRS_DONE
