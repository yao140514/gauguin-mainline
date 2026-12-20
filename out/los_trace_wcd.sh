#!/system/bin/sh
cd /sys/kernel/tracing
echo 0 > tracing_on
echo 0 > events/regmap/regmap_reg_read/enable
echo 0 > events/asoc/snd_soc_dapm_widget_power/enable
echo 16384 > buffer_size_kb
echo 1 > events/regmap/regmap_reg_write/enable
echo > trace
echo 1 > tracing_on
settings put system sound_effects_enabled 1 2>/dev/null
input tap 540 1000
sleep 1
input tap 540 1000
sleep 1
input tap 540 1000
sleep 1
echo 0 > tracing_on
echo "LINES=$(wc -l < trace)"
echo "WCD_LINES=$(grep -ciE 'wcd|macro' trace)"
echo "===SAMPLE_WCD==="
grep -iE 'wcd|macro' trace | head -80
echo "===DMESG_WCD==="
dmesg | grep -iE 'wcd937|bolero|rx_macro|tx_macro' | tail -15
