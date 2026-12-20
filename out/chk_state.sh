#!/bin/sh
echo "=== uptime ==="
uptime
echo "=== procs ==="
pgrep -a wireplumber 2>/dev/null
pgrep -a pipewire 2>/dev/null
pgrep -a aplay 2>/dev/null
echo "=== pcm status ==="
cat /proc/asound/card0/pcm0p/sub0/status
echo "=== dmesg tail 70 ==="
dmesg | tail -70
echo DONE
