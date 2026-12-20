#!/bin/sh
# 查看 MM 是否还在运行与完整日志
systemctl is-active ModemManager
systemctl status ModemManager --no-pager 2>&1 | head -12
echo "=== journal since restart ==="
journalctl -u ModemManager --no-pager --since "20:14:38" 2>&1 | tail -40
