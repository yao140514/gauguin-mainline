#!/bin/sh
echo "=== cset 0dB verbose ==="
amixer -c 0 cset name='Digital PCM Volume' 0dB 2>&1
amixer -c 0 cget name='Digital PCM Volume' 2>&1 | head -7
echo "=== analog ==="
amixer -c 0 cset name='Analog PCM Volume' 0.5dB 2>&1 | tail -1
amixer -c 0 cget name='Analog PCM Volume' 2>&1 | head -4
echo "=== store ==="
alsactl store 2>&1; echo store_rc=$?
grep -n -A3 "name 'Digital PCM Volume'" /var/lib/alsa/asound.state | head -8
echo "=== wdt unit ==="
grep ExecStart /etc/systemd/system/wdt-feed.service
ls -la /etc/systemd/system/wdt-feed.service
echo "=== play test 3s ==="
( aplay -D plughw:0,0 /tmp/t440.wav >/dev/null 2>&1; echo aplay_rc=$? >/tmp/ap3.rc ) &
sleep 1.2
amixer -c 0 cget name='Digital PCM Volume' 2>&1 | head -4
wait; cat /tmp/ap3.rc
echo VOL2_DONE
