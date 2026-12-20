#!/system/bin/sh
cd /sys/kernel/tracing || exit 1
echo 0 > tracing_on
echo 16384 > buffer_size_kb
echo 1 > events/regmap/regmap_reg_write/enable
echo 1 > events/asoc/snd_soc_dapm_widget_power/enable
echo 0 > events/regmap/regmap_reg_read/enable 2>/dev/null
echo > trace
cat /proc/interrupts > /data/local/tmp/irq_before.txt
echo 1 > tracing_on
am start -a android.intent.action.VIEW -d content://media/external/audio/media/38 -t audio/wav org.lineageos.twelve 2>&1 | head -3
sleep 4
cat /proc/interrupts > /data/local/tmp/irq_during.txt
dumpsys media_session 2>/dev/null | grep -iE 'state=|package=' | head -6 > /data/local/tmp/media_state2.txt
sleep 3
echo 0 > tracing_on
cp trace /data/local/tmp/trace_play2.txt
echo LINES=$(wc -l < trace) > /data/local/tmp/trace_play2_stat.txt
echo WCD=$(grep -ciE 'wcd' trace) >> /data/local/tmp/trace_play2_stat.txt
echo BOLERO=$(grep -ciE 'bolero' trace) >> /data/local/tmp/trace_play2_stat.txt
echo DAPM=$(grep -ciE 'dapm' trace) >> /data/local/tmp/trace_play2_stat.txt
dmesg | grep -iE 'wcd937|bolero|rx_macro|swr|codec' | tail -30 > /data/local/tmp/dmesg_audio2.txt
echo GOLDEN2_DONE
