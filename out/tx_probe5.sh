#!/bin/sh
echo "=== pcm users ==="
ps -ef | grep -iE 'aplay|arecord|pipewire|pulseaudio|alsa' | grep -v grep
fuser -v /dev/snd/* 2>&1 | head -20
echo "=== pcm status ==="
for f in /proc/asound/card0/pcm0p/sub0/status /proc/asound/card0/pcm0c/sub0/status; do echo "--- $f"; cat $f 2>&1; done
echo "=== dmesg all q6/asoc lines ==="
dmesg | grep -iE 'q6|asoc|apr' | tail -80
echo "=== dmesg 10325 ==="
dmesg | grep -i '10325' | tail -10
