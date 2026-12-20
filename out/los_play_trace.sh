#!/system/bin/sh
cd /sys/kernel/tracing
echo 0 > tracing_on
echo 16384 > buffer_size_kb
echo 1 > events/regmap/regmap_reg_write/enable
echo > trace
echo 1 > tracing_on
am start -a android.intent.action.VIEW -d content://media/external/audio/media/38 -t audio/wav org.lineageos.twelve 2>&1 | head -5
sleep 4
echo "===AUDIO_STATE==="
dumpsys media_session 2>/dev/null | grep -iE 'state=|package=' | head -8
echo "===WCD_TRACE==="
echo "LINES=$(wc -l < trace)"
echo "WCD=$(grep -ciE 'wcd' trace)"
echo "MACRO=$(grep -ciE 'macro' trace)"
grep -iE 'wcd|macro' trace | head -40
echo "===DMESG==="
dmesg | grep -iE 'wcd937|bolero|rx_macro' | tail -10
