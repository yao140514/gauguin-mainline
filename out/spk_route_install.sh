#!/bin/sh
echo "=== status check ==="
systemctl is-active phosh iio-sensor-proxy hexagonrpcd-adsp-sensorspd 2>&1
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasAccelerometer 2>&1
echo "=== install spk-route ==="
cat > /usr/local/bin/spk-route-on.sh <<'EOS'
#!/bin/sh
# 开机设置 CS35L41 扬声器路由（等 card0 出现后）
for i in $(seq 1 90); do
  amixer -c 0 cget name='TERT_MI2S_RX Audio Mixer MultiMedia1' >/dev/null 2>&1 && break
  sleep 1
done
sleep 2
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 1 >/dev/null 2>&1
amixer -c 0 cset name='Digital PCM Volume' 0dB >/dev/null 2>&1
amixer -c 0 cset name='Analog PCM Volume' 0.5dB >/dev/null 2>&1
exit 0
EOS
chmod +x /usr/local/bin/spk-route-on.sh
cat > /etc/systemd/system/spk-route.service <<'EOS'
[Unit]
Description=CS35L41 speaker routing (TERT MI2S2 mixer on)
After=multi-user.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/spk-route-on.sh
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOS
systemctl daemon-reload
systemctl enable spk-route.service 2>&1 | tail -1
echo "=== test run ==="
systemctl start spk-route.service
amixer -c 0 cget name='TERT_MI2S_RX Audio Mixer MultiMedia1' 2>&1 | grep values
amixer -c 0 cget name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 2>&1 | grep values
echo SPKROUTE_DONE
