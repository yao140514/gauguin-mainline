#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
which strace >/dev/null || apt-get install -y -qq strace >/dev/null 2>&1
echo "=== strace aplay ioctl ==="
timeout 12 strace -f -e trace=ioctl aplay -D hw:0,0 /tmp/t.wav 2>&1 | grep -E "SNDRV|EIO|ENOTTY|EPIPE|clock|write" | tail -25
echo "=== 内核 dmesg ==="
dmesg | tail -10
echo AUDIO_APLAY_STRACE_DONE
'
echo RC=$?
