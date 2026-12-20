#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== lpass-rx-macro.c volume controls ==="
grep -n "Digital Volume\|RX_VOL_CTL\|VOL_MIX" $K/sound/soc/codecs/lpass-rx-macro.c | head -30
echo "=== define regs ==="
grep -nE "define *CDC_RX_RX0_(RX_VOL|.*VOL)" $K/sound/soc/codecs/lpass-rx-macro.c | head -20
echo "=== defaults in lpass-rx-macro reg_defaults (RX_VOL) ==="
grep -n "RX_VOL_CTL\|RX_VOL_MIX" $K/sound/soc/codecs/lpass-rx-macro.c | head -30
echo "=== device amixer values ==="
ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56 '
for c in "RX_RX0 Digital Volume" "RX_RX0 Mix Digital Volume" "RX_RX1 Digital Volume" "RX_RX1 Mix Digital Volume" "RX_RX2 Digital Volume" "RX_RX2 Mix Digital Volume" "HPH Type" "HPHL Impedance" "HPHR Impedance" "HPHL Volume" "HPHR Volume" "RX HPH Mode" "RX_HPH PWR Mode"; do
  printf "%-28s " "$c"; amixer -c 0 cget name="$c" 2>/dev/null | grep -oE "values=.*|item0=.*" | tail -1
done
'
echo REFS_VOL_DONE
