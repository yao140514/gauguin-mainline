#!/bin/sh
CARD="/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G"
echo "=== wdt check ==="
head -8 /etc/systemd/system/wdt-feed.service
ps auxww | grep -E "wdt-feed|watchdog" | grep -v grep | head -3
systemctl show -p RuntimeWatchdogUSec -p RebootWatchdogUSec
echo "=== install strace ==="
timeout 120 apt-get install -y strace >/tmp/apt_strace.log 2>&1; echo "apt rc=$?"; tail -2 /tmp/apt_strace.log
echo "=== setup mixers ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='ADC2_MIXER Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 MUX' 'INP3' >/dev/null 2>&1
amixer -c 0 cset name='TX DEC1 MUX' 'SWR_MIC' >/dev/null 2>&1
amixer -c 0 cset name='TX SMIC MUX1' 'ADC2' >/dev/null 2>&1
amixer -c 0 cset name='TX_AIF1_CAP Mixer DEC1' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Switch' 1 >/dev/null 2>&1
amixer -c 0 cset name='ADC2 Volume' 10 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
( timeout 6 arecord -D plughw:0,0 -f S16_LE -r 48000 -c 1 -d 3 /tmp/rec5.wav >/tmp/arec5.log 2>&1; echo "rc=$?" >/tmp/arec5.rc ) &
sleep 0.10
echo "--- status @0.10:"; cat /proc/asound/card0/pcm0c/sub0/status 2>/dev/null | head -3
for w in "TX_AIF1 CAP" "TX DEC1 MUX" "TX SMIC MUX1" "TX SWR_ADC2"; do printf "txm %-16s: " "$w"; head -c 42 "$CARD/3220000.txmacro/dapm/$w" 2>&1 | tr '\n' ' '; echo; done
for w in "ADC2_OUTPUT" "ADC2" "MIC BIAS3"; do printf "codec %-14s: " "$w"; head -c 42 "$CARD/audio-codec-0/dapm/$w" 2>&1 | tr '\n' ' '; echo; done
sleep 0.25
echo "--- status @0.35:"; cat /proc/asound/card0/pcm0c/sub0/status 2>/dev/null | head -3
wait
echo "=== rc ==="; cat /tmp/arec5.rc 2>/dev/null; tail -2 /tmp/arec5.log
echo "=== dmesg tail 30 ==="; dmesg | tail -30
amixer -c 0 cset name='ADC2 Switch' 0 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 0 >/dev/null 2>&1
echo TX5_DONE
