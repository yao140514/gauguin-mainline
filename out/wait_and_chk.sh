#!/bin/sh
sleep 18
echo "=== uptime ==="; uptime
echo "=== wpctl status ==="
su gauguin -s /bin/sh -c 'HOME=/home/gauguin XDG_RUNTIME_DIR=/run/user/1000 wpctl status 2>&1' | head -32
echo "=== inspect builtin device ==="
ID=$(su gauguin -s /bin/sh -c 'XDG_RUNTIME_DIR=/run/user/1000 wpctl status 2>&1' | awk '/Devices:/{f=1;next} f&&/^[ ]*[0-9]+\./{gsub(/\./,"");print $1; exit}')
echo "devid=$ID"
[ -n "$ID" ] && su gauguin -s /bin/sh -c "XDG_RUNTIME_DIR=/run/user/1000 wpctl inspect $ID 2>&1" | head -45
echo "=== pipewire/alsa journal ==="
journalctl -b --no-pager 2>/dev/null | grep -iE "pipewire|wireplumber|alsa|spa" | tail -25
echo WAITCHK_DONE
