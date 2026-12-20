#!/bin/sh
echo "=== net check on device ==="
for u in https://gitlab.freedesktop.org/ https://raw.githubusercontent.com/ https://sources.debian.org/ http://archive.ubuntu.com/ubuntu/; do
  echo -n "$u -> "
  curl -sS -m 12 -o /dev/null -w '%{http_code}\n' "$u" 2>&1 | tail -1
done
echo "=== apt sources ==="
ls /etc/apt/sources.list.d/ 2>&1
grep -rh "^deb" /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null | head -10
echo "=== mm service ==="
systemctl cat ModemManager.service 2>&1 | grep -E "ExecStart|Environment" | head
echo "=== libqmi version ==="
dpkg -l libqmi-glib5 modemmanager 2>/dev/null | tail -3
echo "=== DONE ==="
