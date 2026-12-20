#!/bin/bash
D=/home/yao14/gauguin/los24/arch/arm64/boot/dts/vendor/qcom
echo "=== gauguin dts files ==="
ls $D | grep -i gauguin | head -20
echo "=== grep jack / fsa / switch / headphone in gauguin audio dts ==="
grep -rniE "fsa|jack|headset|headphone|hp_det|hph|switch|aud_ref|cdnc" $D/gauguin*audio* $D/gauguin-sm6350*.dtsi 2>/dev/null | head -50
echo "=== wcd937x node in gauguin audio overlay ==="
for f in $D/gauguin*audio*; do echo "--- $f"; grep -n "wcd937x\|wcd9370\|cdc-vdd\|qcom,cdc\|msm-cdc-supply" $f | head -30; done
echo V_JACK_DONE
