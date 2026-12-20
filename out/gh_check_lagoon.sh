#!/bin/bash
export http_proxy=http://127.0.0.1:7897
export https_proxy=http://127.0.0.1:7897
echo "=== edk2-msm issues/PRs mentioning sm7225/sm6350/lagoon/gauguin ==="
for q in sm7225 sm6350 lagoon gauguin; do
  echo "--- $q"
  curl -s -m 15 "https://api.github.com/search/issues?q=$q+repo:edk2-porting/edk2-msm&per_page=5" | python3 -c "
import sys,json
try:
    d=json.load(sys.stdin)
    print('total',d.get('total_count'))
    for it in d.get('items',[])[:5]:
        print(' ',it.get('number'), it.get('title'), it.get('html_url'))
except Exception as e:
    print('parse err',e)
"
done
echo "=== repos search ==="
for q in "edk2+sm6350" "edk2+sm7225" "uefi+gauguin" "uefi+lagoon"; do
  echo "--- $q"
  curl -s -m 15 "https://api.github.com/search/repositories?q=$q&per_page=5" | python3 -c "
import sys,json
try:
    d=json.load(sys.stdin)
    print('total',d.get('total_count'))
    for it in d.get('items',[])[:5]:
        print(' ',it.get('full_name'), '|', (it.get('description') or '')[:80])
except Exception as e:
    print('parse err',e)
"
done
