#!/bin/sh
# 持久化 CS35L41 增益（asound.state），并装一个 spk-play 便捷脚本
echo "=== cget digital/analog ==="
amixer -c 0 cget name='Digital PCM Volume' 2>&1 | tail -3
amixer -c 0 cget name='Analog PCM Volume' 2>&1 | tail -2
echo "=== set TERT mixer off, store state ==="
amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 0 2>&1 | tail -1
which alsactl
alsactl store 2>&1; echo "store_rc=$?"
ls -la /var/lib/alsa/asound.state 2>&1
grep -n -A2 "TERT_MI2S_RX Audio Mixer MultiMedia1'\|Digital PCM Volume'\|Analog PCM Volume'" /var/lib/alsa/asound.state 2>/dev/null | head -20
echo "=== install spk-play ==="
cat > /usr/local/bin/spk-play <<'EOS'
#!/bin/sh
# 通过 CS35L41 扬声器（TERTIARY MI2S2）播放: spk-play file.wav
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 1 >/dev/null 2>&1
exec aplay -D plughw:0,0 "$@"
EOS
chmod +x /usr/local/bin/spk-play
ls -la /usr/local/bin/spk-play
echo "=== done ==="
