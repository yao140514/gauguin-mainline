#!/bin/bash
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"

$SSH '
pkill -f pyhttp_dev.py 2>/dev/null
sleep 0.3
systemd-run --unit=pyhttp --collect /usr/bin/python3 /tmp/pyhttp_dev.py 8899 2>&1 | tail -2
sleep 1.5
systemctl is-active pyhttp
systemctl status pyhttp --no-pager -l 2>&1 | tail -5
pgrep -af pyhttp_dev.py
'

echo "=== probe from WSL ==="
python3 - <<'PY'
import urllib.request
try:
    r = urllib.request.urlopen("http://192.168.0.56:8899/boot.img", timeout=8)
    print("PROBE status", r.status, "len", r.headers.get("Content-Length"))
    r.close()
except Exception as e:
    print("PROBE ERROR:", e)
PY
echo START2_DONE
