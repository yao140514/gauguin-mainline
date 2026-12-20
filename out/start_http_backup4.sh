#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SCP="scp -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null"
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
$SCP $WS/out/pyhttp_dev.py root@192.168.0.56:/tmp/pyhttp_dev.py
$SSH 'bash -s' < $WS/out/remote_start_http.sh
echo "--- probe from WSL ---"
python3 - <<'PY'
import urllib.request
try:
    r = urllib.request.urlopen("http://192.168.0.56:8899/boot.img", timeout=8)
    print("PROBE status", r.status, "len", r.headers.get("Content-Length"))
    r.close()
except Exception as e:
    print("PROBE ERROR:", e)
PY
echo START4_DONE
