#!/bin/sh
amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 1 >/dev/null 2>&1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='Digital PCM Volume' 0dB >/dev/null 2>&1
amixer -c 0 cset name='Analog PCM Volume' 0.5dB >/dev/null 2>&1
alsactl store 2>&1; echo "store_rc=$?"
echo "=== asound.state entries ==="
grep -n -A1 "TERT_MI2S_RX Audio Mixer MultiMedia1'" /var/lib/alsa/asound.state | head -4
grep -n -A1 "RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1'" /var/lib/alsa/asound.state | head -4
sed -i '/^sleep 2$/d' /usr/local/bin/spk-route-on.sh
cat > /etc/systemd/system/spk-route.service <<'EOS'
[Unit]
Description=CS35L41 speaker routing (TERT MI2S2 mixer on)
After=multi-user.target
Before=phosh.service

[Service]
Type=oneshot
ExecStart=/usr/local/bin/spk-route-on.sh
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOS
systemctl daemon-reload
echo "=== spk-route-on.sh ==="; cat /usr/local/bin/spk-route-on.sh
echo "=== pipewire conf ==="; ls -la /etc/pipewire/pipewire.conf.d/
echo PERSIST_DONE
