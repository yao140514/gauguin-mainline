#!/bin/bash
echo "########## tmp dts grep ##########"
cd /home/yao14/gauguin/tmp || exit 1
for f in gauguin-v4-new.dts gauguin-full-v4.dts gauguin-dts-apps39-stable.dts gauguin-variant-b.dts gauguin-variant-b2.dts; do
  echo "--- $f"
  grep -n -iE 'finger|goodix|fpc|nfc|nq@|qupv3_se[0-9]+_(spi|i2c)' "$f" | head -40
done
echo "########## vendor image ##########"
IMG=/home/yao14/gauguin/tmp/vendor-gauguin.img
echo "--- / listing"
debugfs -R "ls -l /" "$IMG" 2>/dev/null | head -50
echo "--- /lib64/hw"
debugfs -R "ls -l /lib64/hw" "$IMG" 2>/dev/null | grep -iE 'nfc|finger|goodix|fpc|biometric' 
echo "--- /lib64 filter"
debugfs -R "ls -l /lib64" "$IMG" 2>/dev/null | grep -iE 'nfc|finger|goodix|fpc|nxp|sn1|pn5' | head -40
echo "--- /bin/hw and /etc"
debugfs -R "ls -l /bin/hw" "$IMG" 2>/dev/null | grep -iE 'nfc|finger|goodix|fpc|biometric'
debugfs -R "ls -l /firmware" "$IMG" 2>/dev/null | grep -iE 'nfc|goodix|fpc|nxp|sn1|pn5' | head -40
debugfs -R "ls -l /etc" "$IMG" 2>/dev/null | grep -iE 'nfc|finger|goodix|fpc' | head -20
echo "########## done ##########"
