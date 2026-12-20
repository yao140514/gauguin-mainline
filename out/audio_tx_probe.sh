#!/bin/sh
echo "=== uname ==="
uname -a
echo "=== card ==="
cat /proc/asound/cards
echo
echo "=== TX/ADC 相关控件名（只列名字，便于配置）==="
amixer -c 0 contents 2>/dev/null | grep -E "^numid" -A0 >/dev/null
amixer -c 0 scontrols 2>/dev/null | grep -iE "TX|ADC|MIC|DEC|DMIC" | sed 's/^/  /'
echo
echo "=== 当前 RX 相关控件值 ==="
for c in "RX_EAR Mode Switch" "EAR_RDAC Switch" "RDAC3_MUX" "CLSH PA Switch" "HPHL Switch" "HPHR Switch" "HPHL_RDAC Switch" "HPHR_RDAC Switch" "RX HPH Mode"; do
  v=$(amixer -c 0 sget "$c" 2>/dev/null | grep -E "^  (Items|Mono|Front)" | head -1)
  echo "  $c => $v"
done
echo
echo "=== txmacro / swr2 状态 ==="
ls -1 /sys/kernel/debug/soundwire/ 2>/dev/null
echo
echo "=== 音频 dmesg 尾部 ==="
dmesg | grep -iE "wcd937|swr|soundwire|q6|asoc" | tail -15
