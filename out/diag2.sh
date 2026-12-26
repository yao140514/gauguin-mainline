#!/bin/sh
echo "=== wdt unit ==="; grep ExecStart /etc/systemd/system/wdt-feed.service
echo "=== i2c devices ==="; ls /sys/bus/i2c/devices/ 2>/dev/null | tr '\n' ' ' | head -c 400; echo
echo "=== cs35l dmesg ==="; dmesg | grep -iE "cs35l|cirrus|amp" | head -20
echo "=== regmap cs35 ==="; ls /sys/kernel/debug/regmap 2>/dev/null | grep -iE "cs35|7-00" | head
echo "=== mixer now ==="; for n in 'TERT_MI2S_RX Audio Mixer MultiMedia1' 'RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1'; do printf "%s: " "$n"; amixer -c 0 cget name="$n" 2>&1 | grep -m1 values; done
echo "=== dapm ==="
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
ls "$CARD" 2>/dev/null
ls "$CARD"/*/dapm/ 2>/dev/null | grep -iE "TERT|CS35|AMP" | head -20
echo DIAG2_DONE
