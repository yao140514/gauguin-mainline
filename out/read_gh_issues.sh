#!/bin/bash
for n in 23 29; do
  echo "==================== issue $n ===================="
  curl -sS --connect-timeout 8 --max-time 30 "https://api.github.com/repos/linux-msm/hexagonrpc/issues/$n" \
    | python3 -c "import sys,json; d=json.load(sys.stdin); print('TITLE:', d.get('title')); print('STATE:', d.get('state')); print('USER:', d.get('user',{}).get('login')); print('CREATED:', d.get('created_at')); print('BODY:\n' + (d.get('body') or ''))" 2>&1 | head -120
  echo "---- comments ----"
  curl -sS --connect-timeout 8 --max-time 30 "https://api.github.com/repos/linux-msm/hexagonrpc/issues/$n/comments" \
    | python3 -c "
import sys, json
try:
    cs = json.load(sys.stdin)
    for c in cs:
        print('---', c.get('user',{}).get('login'), c.get('created_at'))
        print((c.get('body') or '')[:3000])
except Exception as e:
    print('comments parse error', e)
" 2>&1 | head -200
done
echo GH_ISSUES_DONE
