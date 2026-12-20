#!/bin/bash
# Trace SDW/WCD/AFE call paths during aplay on card0
TR=/sys/kernel/debug/tracing
echo 0 > $TR/tracing_on
echo > $TR/trace
echo > $TR/kprobe_events
echo 8192 > $TR/buffer_size_kb

add() { echo "$1" >> $TR/kprobe_events || echo "FAIL add: $1"; }
add 'p:wcd_setst wcd937x_codec_set_sdw_stream'
add 'r:wcd_setst_r wcd937x_codec_set_sdw_stream ret=$retval'
add 'r:wcd_hwp wcd937x_codec_hw_params ret=$retval'
add 'r:wcd_free wcd937x_codec_free ret=$retval'
add 'r:swrm_hwp qcom_swrm_hw_params ret=$retval'
add 'r:swrm_hwfree qcom_swrm_hw_free ret=$retval'
add 'p:swrm_startup qcom_swrm_startup'
add 'r:sdw_add_slave sdw_stream_add_slave ret=$retval'
add 'p:sdw_prep sdw_prepare_stream'
add 'r:sdw_prep_r sdw_prepare_stream ret=$retval'
add 'p:sdw_en sdw_enable_stream'
add 'r:sdw_en_r sdw_enable_stream ret=$retval'
add 'p:sdw_dis sdw_disable_stream'
add 'p:sdw_deprep sdw_deprepare_stream'
add 'p:sm8250_prep sm8250_snd_prepare'
add 'r:sm8250_prep_r sm8250_snd_prepare ret=$retval'
add 'p:sm8250_startup sm8250_snd_startup'
add 'r:sm8250_startup_r sm8250_snd_startup ret=$retval'
add 'r:q6afe_prep q6afe_dai_prepare ret=$retval'
add 'r:q6afe_start q6afe_port_start ret=$retval'
add 'r:q6asm_prep q6asm_dai_prepare ret=$retval'
add 'p:q6asm_tr q6asm_dai_trigger cmd=$arg3'
add 'r:q6asm_hwp q6asm_dai_hw_params ret=$retval'
add 'p:afe_tr q6afe_dai_trigger'
add 'p:dapm_ev snd_soc_dapm_stream_event'

echo 1 > $TR/events/kprobes/enable
echo 1 > $TR/tracing_on

# mixer routing
amixer -c 0 cset name="RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1" 1 >/dev/null
amixer -c 0 cset name="RDAC3_MUX" 0 >/dev/null
amixer -c 0 cset name="EAR_RDAC Switch" 1 >/dev/null

# gen 1s 440Hz 48k stereo wav
python3 - <<'EOF'
import wave, struct, math
w = wave.open('/tmp/t.wav','w'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(48000)
w.writeframes(b''.join(struct.pack('<hh', int(20000*math.sin(2*math.pi*440*i/48000)), int(20000*math.sin(2*math.pi*440*i/48000))) for i in range(48000)))
w.close()
EOF
echo "--- aplay start $(date +%s.%N)"
timeout 5 aplay -D hw:0,0 /tmp/t.wav 2>&1 | tail -3
echo "--- aplay end $(date +%s.%N) rc=$?"
sleep 1
echo 0 > $TR/tracing_on
echo 1 > /sys/kernel/debug/tracing/events/kprobes/enable 2>/dev/null
echo 0 > $TR/events/kprobes/enable
echo "=== TRACE ==="
cat $TR/trace
echo "=== dmesg tail ==="
dmesg | tail -15
