#!/bin/bash
export http_proxy=http://127.0.0.1:7897
export https_proxy=http://127.0.0.1:7897
for n in 446 354; do
  echo "========== ISSUE $n =========="
  curl -s -m 15 "https://api.github.com/repos/edk2-porting/edk2-msm/issues/$n" | python3 -c "
import sys,json
d=json.load(sys.stdin)
print('title:',d.get('title'))
print('state:',d.get('state'))
print('body:',(d.get('body') or '')[:800])
"
  echo "--- comments ---"
  curl -s -m 15 "https://api.github.com/repos/edk2-porting/edk2-msm/issues/$n/comments?per_page=30" | python3 -c "
import sys,json
d=json.load(sys.stdin)
for c in d:
    print('*', c.get('user',{}).get('login'), ':', (c.get('body') or '')[:500].replace('\n',' '))
"
done
