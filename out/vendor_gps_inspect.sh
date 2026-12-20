#!/bin/bash
# 检查 vendor 镜像里的 GNSS 相关配置/服务（WSL 侧 debugfs 只读）
IMG=/home/yao14/gauguin/tmp/vendor-gauguin.img
echo "=== /etc entries matching gps/gnss/loc/xtra/supl ==="
debugfs -R 'ls -l /etc' "$IMG" 2>/dev/null | grep -iE 'gps|gnss|location|izat|xtra|supl'
echo "=== /etc/init entries matching gnss/gps/loc ==="
debugfs -R 'ls -l /etc/init' "$IMG" 2>/dev/null | grep -iE 'gnss|gps|loc|izat'
echo "=== /etc/xml ==="
debugfs -R 'ls -l /etc' "$IMG" 2>/dev/null | grep -iE 'xml'
echo "=== /bin & /etc/... gnss service ==="
debugfs -R 'ls -l /bin' "$IMG" 2>/dev/null | grep -iE 'gnss|gps|loc|izat'
debugfs -R 'ls -l /lib64/hw' "$IMG" 2>/dev/null | grep -iE 'gps|gnss'
echo "=== /etc/permissions ==="
debugfs -R 'ls -l /etc/permissions' "$IMG" 2>/dev/null | grep -iE 'gps|gnss|location'
echo "=== /data ==="
debugfs -R 'ls -l /' "$IMG" 2>/dev/null | head -40
echo "DONE"
