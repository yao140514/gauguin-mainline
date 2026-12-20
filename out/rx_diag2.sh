#!/bin/sh
echo "=== amixer controls matching ==="
amixer -c 0 controls 2>/dev/null | grep -i -E "name='(RX|HPH|CLSH|COMP|EAR|AUX)" | head -80

echo "=== check hp_full.sh names ==="
for n in "RX HPH Mode" "RX_MACRO RX0 MUX" "RX_MACRO RX1 MUX" "RX INT0_1 MIX1 INP0" "RX INT1_1 MIX1 INP0" "RX INT0 DEM MUX" "RX INT1 DEM MUX" "RX_COMP1 Switch" "RX_COMP2 Switch" "HPHL_COMP Switch" "HPHR_COMP Switch" "HPHL_RDAC Switch" "HPHR_RDAC Switch" "HPHL Switch" "HPHR Switch" "HPHL Volume" "HPHR Volume" "RX_RX0 Digital Volume" "RX_RX1 Digital Volume" "RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1"; do
	out=$(amixer -c 0 cget name="$n" 2>&1)
	rc=$?
	if [ $rc -eq 0 ]; then
		val=$(echo "$out" | grep -o ': values=.*' | head -1)
		echo "OK   [$n] $val"
	else
		echo "FAIL [$n] $(echo "$out" | head -1)"
	fi
done
echo DONE
