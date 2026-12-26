#!/bin/sh
sed -i "s/name='Digital PCM Volume' 0dB/name='Digital PCM Volume' 817/" /usr/local/bin/spk-route-on.sh
grep -n "PCM Volume" /usr/local/bin/spk-route-on.sh
sleep 3
echo "=== dmesg tail (watchdog spam check) ==="
dmesg | tail -3
uptime
echo SRUPDATE_DONE
