#!/system/bin/sh
cd /sys/kernel/tracing
echo 0 > tracing_on
echo 16384 > buffer_size_kb
echo 0 > events/regmap/regmap_reg_read/enable
echo 0 > events/asoc/snd_soc_dapm_widget_power/enable
echo 1 > events/regmap/regmap_reg_write/enable
echo > trace
echo 1 > tracing_on
cmd notification post -S bigtext -t "t" tag "hello" >/dev/null 2>&1
sleep 2
cmd notification post -S bigtext -t "t2" tag2 "hello2" >/dev/null 2>&1
sleep 2
echo 0 > tracing_on
echo "LINES=$(wc -l < trace)"
echo "WCD=$(grep -ciE 'wcd' trace)"
echo "MACRO=$(grep -ciE 'macro' trace)"
echo "===NAMES==="
sed -n 's/.*regmap_reg_write: \([^ ]*\) .*/\1/p' trace | sort | uniq -c | sort -rn | head -15
echo "===WCD_SAMPLE==="
grep -iE 'wcd|macro' trace | head -60
echo "===MEDIA==="
ls /system/media/audio/ringtones 2>/dev/null | head -5
ls /sdcard/Music 2>/dev/null | head -5
