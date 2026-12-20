#!/bin/bash
# 等待 90 秒后重跑设备上的声卡/ADSP 稳定性检查
sleep 90
ssh -o BatchMode=yes root@192.168.0.56 'sh /root/check_sound_stable.sh'
