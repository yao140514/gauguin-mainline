#!/bin/sh
systemctl status audiodiag --no-pager 2>&1 | head -20
echo "=== audiodiag.py ==="
cat /root/audiodiag.py 2>/dev/null | head -80
echo "=== unit ==="
cat /etc/systemd/system/audiodiag.service 2>/dev/null
echo "=== asound.state exists? ==="
ls -l /var/lib/alsa/ 2>&1 | head
echo DONE
