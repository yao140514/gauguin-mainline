#!/bin/bash
# 查看 MM 重启后的最新状态：mmcli 对象、日志、接口
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== mmcli -L ==="
mmcli -L 2>&1
echo "=== systemctl is-active ==="
systemctl is-active ModemManager; systemctl show ModemManager -p MainPID 2>&1
echo "=== MM 日志（22:30:00 之后）==="
journalctl -u ModemManager --since "2026-12-18 22:30:00" --no-pager 2>&1 | tail -45
echo "=== 接口 ==="
ls /sys/class/net/ | tr "\n" " "; echo
ip -br addr 2>/dev/null | grep -E "qmap|rmnet|wwan"
echo "=== 手动 mmcli 再试 ==="
sleep 2
mmcli -L 2>&1
ls /org/freedesktop/ModemManager1/Modem 2>/dev/null
echo MM_STATE_NOW_DONE
' 2>&1
echo "SCRIPT_RC=$?"
