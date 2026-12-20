#!/bin/bash
# Audio diagnosis step 1: mixer controls, kallsyms, soundwire state
echo "=== mixer controls (wcd/swr/hph/ear/rx) ==="
amixer -c 0 controls 2>/dev/null | grep -iE "switch|port|hp|ear|rx|wcd|swr|rdac" | head -80
echo
echo "=== current simple mixer values ==="
for c in "RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1" "RDAC3_MUX" "EAR_RDAC Switch" "HPHL Switch" "HPHR Switch" "CLSH PA Switch" "LO Switch" "EAR_PA Volume" "RX HPH Mode"; do
  v=$(amixer -c 0 cget name="$c" 2>/dev/null | tr '\n' ' ')
  echo "[$c] => $v"
done
echo
echo "=== kallsyms wcd937x / sdw / qcom-soundwire ==="
grep -iE "wcd937|swrm_|sdw_stream_add_slave|sdw_enable_stream|q6afe_dai_trigger|q6afe_dai_prepare|q6afe_cdc|q6asm_dai_trigger|snd_soc_dapm_stream_event|wcd_sdw" /proc/kallsyms | head -80
echo
echo "=== debugfs soundwire ==="
ls /sys/kernel/debug/soundwire/ 2>/dev/null
for d in /sys/kernel/debug/soundwire/master-*/; do echo "--- $d"; ls $d 2>/dev/null; done
echo
echo "=== regmap debugfs ==="
ls /sys/kernel/debug/regmap/ 2>/dev/null | head
echo
echo "=== dmesg audio lines ==="
dmesg | grep -iE "wcd937|swr|soundwire|q6afe|q6asm|asoc|dapm|audio|snd" | tail -60
