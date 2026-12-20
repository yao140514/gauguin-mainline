#!/system/bin/sh
echo "===REGMAP_NAMES_IN_TRACE==="
sed -n 's/.*regmap_reg_write: \([^ ]*\) .*/\1/p' /sys/kernel/tracing/trace | sort | uniq -c | sort -rn | head -20
echo "===BINARIES==="
ls /system/bin /vendor/bin /system/xbin 2>/dev/null | grep -iE 'tiny|alsa|mixer|aplay|amixer|recor|music' | sort -u | head -20
echo "===PKGS==="
pm list packages | grep -iE 'sound|record|audio|music|dsp|fm|ring' | head -20
echo "===SDK==="
ls /sdcard 2>/dev/null | head -10
echo "===HAL_PROC==="
ps -A | grep -iE 'audio|sound|hal' | head -10
