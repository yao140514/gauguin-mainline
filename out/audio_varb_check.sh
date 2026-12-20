#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== uptime/load ==="
date +%T; uptime
echo "=== 声卡 ==="
cat /proc/asound/cards
ls /dev/snd 2>/dev/null
echo "=== dmesg 音频相关 ==="
dmesg | grep -iE "va-macro|rx-macro|tx-macro|macro|soundwire|swr|asoc|snd|wcd|q6afe|q6asm|lpass" | tail -30
echo "=== crash 计数 ==="
dmesg | grep -cE "sensor_process.*crash"
echo "=== audiodiag 最后几行 ==="
tail -12 /root/audiodiag.log
echo "=== R/D 进程现状 ==="
ps -eo pid,stat,comm --sort=-stat | head -5
echo AUDIO_VARB_CHECK_DONE
'
echo RC=$?
