#!/bin/bash
# 重启后验证 apps32 稳定状态
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 'uptime; cat /proc/loadavg; cat /proc/asound/cards; ls -la /etc/systemd/user/ | grep -E "pipewire|wireplumber" || echo NO_MASK_LEFT; echo VERIFY_DONE'
