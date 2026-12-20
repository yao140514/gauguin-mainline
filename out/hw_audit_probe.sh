#!/bin/sh
# Read-only hardware audit for gauguin mainline. Writes only to /tmp/hw_audit.log
LOG=/tmp/hw_audit.log
: > $LOG
echo "=== uname/uptime ===" >> $LOG
uname -a >> $LOG 2>&1
uptime >> $LOG 2>&1
tr '\0' ' ' < /proc/device-tree/model >> $LOG 2>&1; echo >> $LOG
echo "=== i2c devices ===" >> $LOG
for d in /sys/bus/i2c/devices/*; do
  [ -e "$d/name" ] || continue
  echo "$d => $(cat "$d/name" 2>/dev/null) modalias=$(cat "$d/modalias" 2>/dev/null) driver=$(basename $(readlink "$d/driver" 2>/dev/null) 2>/dev/null)" >> $LOG
done
echo "=== i2c adapters ===" >> $LOG
for a in /sys/class/i2c-adapter/i2c-*; do
  echo "$a $(cat $a/name 2>/dev/null)" >> $LOG
done
echo "=== spi devices ===" >> $LOG
for d in /sys/bus/spi/devices/*; do
  [ -e "$d" ] || continue
  echo "$d modalias=$(cat $d/modalias 2>/dev/null) driver=$(basename $(readlink $d/driver 2>/dev/null) 2>/dev/null)" >> $LOG
done
echo "=== platform devices ===" >> $LOG
ls /sys/bus/platform/devices/ >> $LOG 2>&1
echo "=== platform drivers bound (with device) ===" >> $LOG
for d in /sys/bus/platform/devices/*; do
  drv=$(basename $(readlink $d/driver 2>/dev/null) 2>/dev/null)
  [ -n "$drv" ] && [ "$drv" != "driver" ] && echo "$(basename $d) -> $drv" >> $LOG
done
echo "=== classes ===" >> $LOG
for c in leds input hwmon power_supply backlight rtc watchdog thermal net tty udc usb_role extcon iio drm video4linux v4l-subdev sound bluetooth rfkill regulators regulator; do
  echo "--- class/$c" >> $LOG
  ls -l /sys/class/$c/ 2>/dev/null >> $LOG
done
echo "=== iio device names ===" >> $LOG
for d in /sys/bus/iio/devices/*; do echo "$d name=$(cat $d/name 2>/dev/null)" >> $LOG; done
echo "=== dt nodes status=okay ===" >> $LOG
find /proc/device-tree -name status -type f 2>/dev/null | while read f; do
  s=$(tr -d '\0' < "$f" 2>/dev/null)
  n=$(dirname "$f")
  [ "$s" = "okay" ] && echo "OK   ${n#/proc/device-tree}" >> $LOG
done
echo "=== dt nodes status=disabled ===" >> $LOG
find /proc/device-tree -name status -type f 2>/dev/null | while read f; do
  s=$(tr -d '\0' < "$f" 2>/dev/null)
  n=$(dirname "$f")
  [ "$s" = "disabled" ] && echo "DIS  ${n#/proc/device-tree}" >> $LOG
done
echo "=== drivers with no status property (compatible dump, depth<=4) ===" >> $LOG
find /proc/device-tree -maxdepth 6 -name compatible -type f 2>/dev/null | while read f; do
  n=$(dirname "$f")
  [ -e "$n/status" ] && continue
  echo "${n#/proc/device-tree}: $(tr '\0' ',' < $f)" >> $LOG
done
echo "=== dmesg errors ===" >> $LOG
dmesg 2>/dev/null | grep -iE 'error|fail|timeout|not found|probe|deferred|-ENODEV|-EINVAL|no driver|unable' | head -250 >> $LOG
echo "=== dmesg key subsystems ===" >> $LOG
dmesg 2>/dev/null | grep -iE 'wcd937|swr|soundwire|cs35|wsa|asoc|q6|spmi|pm7250|pm6350|pm6150|adc|battery|charger|typec|usb|rtc|wled|backlight|drm|panel|tsens|thermal|watchdog|ipa|rmnet|modem|mpss|adsp|cdsp|ath10k|hci|wcn|nfc|ir-|camera|camss|cci|vfe|csid|finger|goodix|fpc|i2c|spi|mmc|sdhci|ufs|sensor|fastrpc|ssc' | tail -200 >> $LOG
echo "=== modules ===" >> $LOG
lsmod >> $LOG 2>&1
ls /lib/modules >> $LOG 2>&1
echo "=== /dev relevant ===" >> $LOG
ls -l /dev/ >> $LOG 2>&1
echo "=== ssc sensors ===" >> $LOG
which ssccli >> $LOG 2>&1
ssccli --help >> $LOG 2>&1
ssccli --sensor gyroscope >> $LOG 2>&1 &
( sleep 4; kill $! 2>/dev/null ) 2>/dev/null
ssccli --sensor magnetometer >> $LOG 2>&1 &
( sleep 4; kill $! 2>/dev/null ) 2>/dev/null
echo "=== gpio debug ===" >> $LOG
cat /sys/kernel/debug/gpio >> $LOG 2>&1
echo "=== interrupts ===" >> $LOG
head -80 /proc/interrupts >> $LOG 2>&1
echo "=== regulators ===" >> $LOG
for r in /sys/class/regulator/regulator.*; do echo "$(basename $r) $(cat $r/name 2>/dev/null) $(cat $r/state 2>/dev/null)" >> $LOG; done
echo "=== DONE ===" >> $LOG
cat $LOG
