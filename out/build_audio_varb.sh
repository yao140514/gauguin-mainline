#!/bin/bash
LOG=/home/yao14/gauguin/out/build-audio-varb.log
bash /home/yao14/gauguin/scripts/build-gauguin.sh > "$LOG" 2>&1
RC=$?
echo "BUILD_RC=$RC"
sed 's/\x1b\[[0-9;]*m//g' "$LOG" | grep -nE "^==>|!!|error:|Error|失败|未内建|boot\.img" | tail -25
ls -la /home/yao14/gauguin/out/boot.img
echo BUILD_AUDIO_VARB_DONE
