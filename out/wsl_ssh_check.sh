#!/bin/bash
# 用 WSL 的 ssh 检查设备状态（PowerShell 引号陷阱规避：写成脚本再执行）
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 'uptime; cat /proc/loadavg; ls -la /etc/systemd/user/ | grep -E "pipewire|wireplumber" || echo NO_MASK_LEFT'
