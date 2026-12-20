#!/bin/bash
cd /home/yao14/gauguin/dl/tqftpserv-src
echo "=== translate.c 240 行以后 ==="
sed -n '240,420p' translate.c
echo "=== tqftpserv.c 中 translate 相关 ==="
grep -n "translate\|modem_pr\|readonly" tqftpserv.c | head -30
echo VIEW2_DONE
