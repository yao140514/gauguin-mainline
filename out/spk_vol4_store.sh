#!/bin/sh
amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 1 >/dev/null 2>&1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='Digital PCM Volume' 817 >/dev/null 2>&1
alsactl store 2>&1; echo store_rc=$?
echo "=== asound.state checks ==="
grep -n -A1 "name 'Digital PCM Volume'" /var/lib/alsa/asound.state | head -3
grep -n -A1 "TERT_MI2S_RX Audio Mixer MultiMedia1'" /var/lib/alsa/asound.state | head -3
grep -n -A1 "RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1'" /var/lib/alsa/asound.state | head -3
echo "=== wdt origin check ==="
ls -la /usr/lib/systemd/system/wdt-feed.service /lib/systemd/system/wdt-feed.service 2>&1
head -8 /usr/lib/systemd/system/wdt-feed.service 2>/dev/null
ls /etc/systemd/system/*.wants/*wdt* /usr/lib/systemd/system/*.wants/*wdt* 2>/dev/null
echo VOL4_DONE
