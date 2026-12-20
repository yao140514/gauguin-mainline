#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SCP="scp -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"

$SCP $WS/out/pyhttp_dev.py root@192.168.0.56:/tmp/pyhttp_dev.py
$SSH root@192.168.0.56 '
pkill -f pyhttp_dev.py 2>/dev/null
sleep 0.5
nohup python3 /tmp/pyhttp_dev.py 8899 </dev/null >/tmp/pyhttp.log 2>&1 &
sleep 1.5
cat /tmp/pyhttp.log
echo "--- localhost test ---"
python3 - <<PY
import urllib.request
r = urllib.request.urlopen("http://127.0.0.1:8899/boot.img", timeout=5)
print("status", r.status, "len", r.headers.get("Content-Length"))
r.close()
PY
pgrep -af pyhttp_dev.py
echo HTTP_STARTED
'
echo RC=$?
