#!/bin/bash
cd /home/yao14/gauguin/linux-7.3.7
echo "=== pm8941 驱动文件 ==="
ls drivers/input/misc/ | grep -iE "pm8941|pwrkey|qpnp|pon"
echo "=== 驱动中 resin 相关 ==="
grep -n -iE "resin|KEY_VOLUMEDOWN|linux,code|code" drivers/input/misc/pm8941-pwrkey.c 2>/dev/null | head -30
echo "=== full-v4 DTS 中 v3 标记位置 ==="
grep -n "gauguin sound codec v3\|gauguin sound codec v4\|gauguin sound card v2" /home/yao14/gauguin/tmp/gauguin-full-v4.dts
echo "=== full-v4 DTS 700-720 行 ==="
sed -n '700,720p' /home/yao14/gauguin/tmp/gauguin-full-v4.dts
echo "=== full-v4 DTS 末尾 30 行 ==="
tail -30 /home/yao14/gauguin/tmp/gauguin-full-v4.dts
echo PWRKEY_DRV_DONE
