#!/bin/bash
echo "=== uname ==="
uname -a
echo "=== cards ==="
cat /proc/asound/cards 2>/dev/null
echo "=== pcm devices ==="
ls /proc/asound/card0/ 2>/dev/null
cat /proc/asound/card0/pcm0p/info 2>/dev/null | head -5
cat /proc/asound/card0/pcm0c/info 2>/dev/null | head -5
echo "=== dmesg asoc/audio errors ==="
dmesg | grep -iE "asoc|snd|audio|wcd|swr|q6|dai" | tail -25
echo "=== controls: RX MIX TX / TX_CODEC / ECHO ==="
amixer -c 0 controls 2>/dev/null | grep -iE "RX MIX TX|TX_CODEC_DMA|ECHO|RX_AIF" | head -40
echo "=== mixer values ==="
amixer -c 0 cget name='RX MIX TX0 MUX' 2>/dev/null | tr '\n' ' '; echo
