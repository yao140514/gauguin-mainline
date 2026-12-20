#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== ModemManager --help ==="
ModemManager --help 2>&1 | head -40
echo "=== /etc/ModemManager 配置 ==="
ls -la /etc/ModemManager/ 2>/dev/null
echo "=== 相关 mmcli 选项 ==="
mmcli --help 2>&1 | grep -iE "location|assist" | head
mmcli --help-location 2>&1 | head -25
echo MM_LOC_HELP_DONE
' 2>&1
echo "SCRIPT_RC=$?"
