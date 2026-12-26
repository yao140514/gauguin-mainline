#!/bin/sh
echo "=== state ==="; uname -a; uptime
echo "=== mixer ==="
for n in 'TERT_MI2S_RX Audio Mixer MultiMedia1' 'RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 'Digital PCM Volume' 'Analog PCM Volume'; do printf "%s: " "$n"; amixer -c 0 cget name="$n" 2>&1 | grep -m1 values; done
echo "=== wpctl ==="
su gauguin -s /bin/sh -c 'HOME=/home/gauguin XDG_RUNTIME_DIR=/run/user/1000 timeout 5 wpctl status 2>&1' | sed -n '1,26p'
echo "=== procs ==="; ps auxww | grep -E "firefox|thorium|chrom" | grep -v grep | head -4
echo "=== cs35l41 devices ==="
ls -la /sys/bus/i2c/devices/7-0040 /sys/bus/i2c/devices/7-0041 2>&1 | head -24
ls /sys/kernel/debug/regmap 2>/dev/null | head -10
echo "=== dmesg tail (audio) ==="
dmesg | grep -iE "cs35l|Q6RT|Q6PREP|Q6EV|Main AMP|TERT|afe|mi2s" | tail -25
echo "=== dapm ==="
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
ls "$CARD" 2>/dev/null | head
ls "$CARD"/*/dapm/ 2>/dev/null | grep -iE "TERT|CS35|AMP|MI2S" | head -20
echo DIAG_NOW_DONE
