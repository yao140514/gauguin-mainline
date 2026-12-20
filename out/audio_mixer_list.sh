#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== aplay -l ==="
aplay -l 2>&1 | head -15
echo "=== scontrols ==="
amixer -c 0 scontrols 2>&1 | head -80
echo "=== scontrols 总数 ==="
amixer -c 0 scontrols 2>&1 | wc -l
echo AUDIO_MIXER_LIST_DONE
'
echo RC=$?
