#!/bin/bash
ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56 '
echo "=== uname ==="; uname -a
echo "=== uptime ==="; uptime
echo "=== snd ==="; ls -la /dev/snd 2>&1
aplay -l 2>&1
echo "=== pcm status ==="; cat /proc/asound/card0/pcm0p/sub0/status 2>&1; cat /proc/asound/card0/pcm0c/sub0/status 2>&1
echo "=== mixer state file ==="; ls -la /var/lib/alsa/ 2>&1
echo "=== controls grep ==="
amixer -c 0 controls 2>&1 | grep -iE "RX HPH|CLSH|RX0 MUX|RX INT0|EAR|HPH|RDAC3|Digital Volume|HPHL|HPHR|RX_MACRO|RDAC" | head -50
echo "=== dmesg audio ==="
dmesg | grep -iE "wcd937x|soundwire|q6|bolero|lpass|asoc|sm8250|snd|rx_macro|tx_macro|swr" | tail -35
echo "=== audio userspace ==="
for s in pipewire wireplumber pipewire-pulse; do echo -n "$s: "; systemctl is-active $s 2>&1; done
ps -ef | grep -E "pipewire|wireplumber|pulse" | grep -v grep | head -5
echo "=== /tmp files ==="
ls /tmp/*.wav /tmp/*.sh /tmp/*.py 2>&1 | head -20
echo "=== /root scripts ==="
ls /root/*.sh /root/*.py 2>&1 | head -30
echo RESUME_CHK_DONE
'
echo RC=$?
