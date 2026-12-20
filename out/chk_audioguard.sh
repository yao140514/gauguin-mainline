#!/bin/sh
echo "=== audio-guard.service ==="
cat /etc/systemd/system/audio-guard.service
echo "=== status ==="
systemctl status audio-guard --no-pager 2>&1 | head -25
echo "=== consolehub.service ==="
cat /etc/systemd/system/consolehub.service
echo "=== sleep test ==="
/usr/bin/python3 -c "import time,subprocess; t=time.time(); subprocess.run(['sleep','0.05']); print('sleep 0.05 took', round(time.time()-t,3))"
echo DONE
