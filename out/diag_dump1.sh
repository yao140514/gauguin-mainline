#!/bin/sh
# read-only state dump (no playback)
LOG=/tmp/diag1.log
: > $LOG
echo "=== uname ===" >> $LOG
uname -a >> $LOG 2>&1

echo "=== dmesg audio/swr related (boot) ===" >> $LOG
dmesg | grep -iE 'swr|soundwire|wcd937|wcd9|q6afe|q6asm|q6adm|q6routing|audioreach|sfc|adsp|snd|asoc|lpass|rxmacro|rx-macro' | tail -120 >> $LOG 2>&1

echo "=== debugfs soundwire tree ===" >> $LOG
find /sys/kernel/debug/soundwire -maxdepth 4 2>/dev/null >> $LOG 2>&1
echo "=== debugfs regmap entries ===" >> $LOG
ls -la /sys/kernel/debug/regmap/ 2>/dev/null >> $LOG 2>&1
echo "=== debugfs top ===" >> $LOG
ls /sys/kernel/debug/ 2>/dev/null >> $LOG 2>&1
echo "=== dynamic debug config ===" >> $LOG
ls /sys/kernel/debug/dynamic_debug/ 2>/dev/null >> $LOG 2>&1
(zcat /proc/config.gz 2>/dev/null || cat /boot/config 2>/dev/null) | grep -E 'DYNAMIC_DEBUG|DEBUG_FS' >> $LOG 2>&1

echo "=== soundwire masters ===" >> $LOG
ls -la /sys/bus/soundwire/devices/ >> $LOG 2>&1
for d in /sys/bus/soundwire/devices/*; do
  echo "--- $d" >> $LOG
  cat $d/uevent 2>/dev/null >> $LOG
done

MST=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
echo "=== master key regs (idle) ===" >> $LOG
grep -E '^0x0(014|040|044|048|04c|090|100|104):|^0x10(1c|44|48|4c|5c|90):' "$MST" >> $LOG 2>&1

echo "=== pinctrl / clk ===" >> $LOG
cat /sys/kernel/debug/clk/clk_summary 2>/dev/null | grep -iE 'swr|rx_macro|rx macro|lpass|audio' | head -40 >> $LOG 2>&1

echo "=== done ===" >> $LOG
cat $LOG
