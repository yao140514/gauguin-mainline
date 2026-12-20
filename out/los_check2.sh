#!/system/bin/sh
echo "===DMESG_WCD==="
dmesg | grep -iE 'wcd937|bolero|wsa|aw882|cs35|rx_macro|tx_macro|wcd937x' | tail -30
echo "===AUDIO_PLAYERS==="
dumpsys audio | grep -iE 'AudioPlaybackConfiguration' | head -12
echo "===TRACE_HEAD==="
head -3 /sys/kernel/tracing/trace
echo "===DMESG_TAIL==="
dmesg | tail -3
echo "===MIXER_PRESENT==="
ls /proc/asound/card0/ | grep -E 'pcm0p|pcm0c'
