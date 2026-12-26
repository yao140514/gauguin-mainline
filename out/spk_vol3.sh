#!/bin/sh
echo "=== set raw 817 (0dB) ==="
amixer -c 0 cset name='Digital PCM Volume' 817 2>&1 | tail -3
amixer -c 0 cget name='Digital PCM Volume' 2>&1 | sed -n '1,4p'
echo "=== wdt-feed investigation ==="
grep -rn "wdt-feed" /etc/tmpfiles.d /usr/lib/tmpfiles.d /usr/local/bin /usr/local/sbin 2>/dev/null | head -5
ls -la /etc/systemd/system/wdt-feed.service* 2>/dev/null
systemctl status wdt-feed --no-pager 2>&1 | head -6
echo "=== play test ==="
( aplay -D plughw:0,0 /tmp/t440.wav >/dev/null 2>&1; echo aplay_rc=$? >/tmp/ap4.rc ) &
sleep 1.2
amixer -c 0 cget name='Digital PCM Volume' 2>&1 | sed -n '3,4p'
cat /sys/kernel/debug/regmap/0-0040/registers | grep -E "^00043" | head -4
wait; cat /tmp/ap4.rc 2>/dev/null
echo VOL3_DONE
