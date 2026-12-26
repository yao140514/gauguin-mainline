#!/bin/sh
echo "=== PCM volume cget (full, with dB) ==="
amixer -c 0 cget name='Digital PCM Volume' 2>&1
amixer -c 0 cget name='Analog PCM Volume' 2>&1
echo "=== set 0dB / 0.5dB ==="
amixer -c 0 cset name='Digital PCM Volume' 0dB 2>&1 | tail -2
amixer -c 0 cset name='Analog PCM Volume' 0.5dB 2>&1 | tail -2
amixer -c 0 cget name='Digital PCM Volume' 2>&1
amixer -c 0 cget name='Analog PCM Volume' 2>&1
echo "=== play 3s 440Hz via aplay ==="
( aplay -D plughw:0,0 /tmp/t440.wav >/tmp/ap2.log 2>&1; echo rc=$? >/tmp/ap2.rc ) &
sleep 1.2
echo "--- during: TERT mixer:"; amixer -c 0 cget name='TERT_MI2S_RX Audio Mixer MultiMedia1' 2>&1 | tail -1
cat /sys/kernel/debug/regmap/0-0040/registers 2>/dev/null | grep -E "^00043|^0001|^0002|^00100(9|8)" | head -12
wait
cat /tmp/ap2.rc; tail -1 /tmp/ap2.log
echo SPKVOLCHK_DONE
