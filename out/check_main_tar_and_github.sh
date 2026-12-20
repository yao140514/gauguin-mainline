#!/bin/bash
cd /home/yao14/gauguin/dl
ls -la hexagonrpc*.tar.gz
echo "=== main grep ==="
ls -d hexagonrpc-main* 2>/dev/null | head
grep -rn "sns_registry" hexagonrpc-main* 2>/dev/null | head -10
echo "=== GitHub issue/PR 搜索 sns_registry ==="
curl -sS --connect-timeout 8 --max-time 30 "https://api.github.com/search/issues?q=repo:linux-msm/hexagonrpc+sns_registry" 2>&1 | grep -E '"title"|"html_url"|"total_count"' | head -10
curl -sS --connect-timeout 8 --max-time 30 "https://api.github.com/search/issues?q=repo:linux-msm/hexagonrpc+sm6350" 2>&1 | grep -E '"title"|"html_url"|"total_count"' | head -10
echo "=== 搜索 sns_registry 代码（grep.app API） ==="
curl -sS --connect-timeout 8 --max-time 30 "https://grep.app/api/search?q=sns_registry" 2>&1 | head -c 1500
echo
echo MAIN_TAR_CHECK_DONE
