#!/bin/sh
cat > /usr/local/bin/wait-ssc <<'EOS'
#!/bin/sh
# 等 SSC 传感器就绪（iio-sensor-proxy 启动前调用，避免 registry timeout -> 无加速度计）
for i in $(seq 1 30); do
  if timeout 5 ssccli --sensor accelerometer >/dev/null 2>&1; then exit 0; fi
  sleep 2
done
exit 0
EOS
chmod +x /usr/local/bin/wait-ssc
TS=$(date +%m%d-%H%M%S)
cp /etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf "/etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf.bak-$TS"
cat > /etc/systemd/system/iio-sensor-proxy.service.d/after-hexagon.conf <<'EOS'
[Unit]
After=hexagonrpcd-adsp-sensorspd.service
Wants=hexagonrpcd-adsp-sensorspd.service

[Service]
ExecStartPre=/usr/local/bin/wait-ssc
EOS
cp /etc/systemd/system/phosh.service.d/wait-iio.conf "/etc/systemd/system/phosh.service.d/wait-iio.conf.bak-$TS"
cat > /etc/systemd/system/phosh.service.d/wait-iio.conf <<'EOS'
[Service]
ExecStartPre=/usr/local/bin/wait-iio-accel
TimeoutStartSec=120
EOS
systemctl daemon-reload
echo "=== restart iio-sensor-proxy to test wait-ssc ==="
systemctl restart iio-sensor-proxy
sleep 2
systemctl is-active iio-sensor-proxy
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasAccelerometer 2>&1
echo "=== phosh still active ==="; systemctl is-active phosh
echo FIX4_DONE
