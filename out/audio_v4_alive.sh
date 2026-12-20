#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== 撤销 guard ==="
echo ok > /root/.audio_alive
rm -f /root/.audio_guard
systemctl disable audio-guard.service 2>&1 | tail -1
echo "=== uptime/load ==="
date +%T; uptime
echo "=== dmesg 音频（wcd/swr/macro/asoc/snd） ==="
dmesg | grep -iE "wcd937|wcd|soundwire|swr|macro|asoc|snd-|codec|bolero|mbhc|jack" | tail -40
echo "=== /proc/asound ==="
cat /proc/asound/cards
ls /proc/asound/ 2>/dev/null
echo "=== 装 alsa-utils ==="
export DEBIAN_FRONTEND=noninteractive
apt-get install -y -qq --no-install-recommends alsa-utils 2>&1 | tail -1
which aplay amixer speaker-test
echo "=== sound devices ==="
ls -la /dev/snd 2>/dev/null
cat /proc/asound/devices 2>/dev/null
echo "=== 声卡组件 ==="
for c in /sys/class/sound/card*; do echo "$c $(cat $c/id 2>/dev/null)"; done
echo AUDIO_V4_ALIVE_DONE
'
echo RC=$?
