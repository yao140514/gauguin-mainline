#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== /proc/asound/cards ==="
cat /proc/asound/cards 2>&1
echo "=== aplay -l ==="
aplay -l 2>&1 | head -10
echo "=== 声卡组件 ==="
ls /sys/class/sound/ 2>/dev/null | head -20
echo "=== dmesg sound/asoc/wcd/swr/lpass ==="
dmesg | grep -iE "asoc|soundwire|swr|wcd|snd|audio|q6apm|q6afe|adsp.*(apr|apr)" | tail -40
echo "=== lpass/wcd 相关 proc ==="
ls /proc/asound/card0 2>/dev/null | head
cat /proc/asound/card0/pcm0p/sub0/info 2>/dev/null | head -5
echo SOUND_STATUS_DONE
'
echo RC=$?
