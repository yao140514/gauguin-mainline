#!/bin/sh
cat > /usr/local/bin/wait-ssc <<'EOS'
#!/bin/sh
# 等 SSC 传感器就绪（iio-sensor-proxy 启动前调用）
# 注意 ssccli 是流式输出不会自己退出 -> 用 timeout + grep 判断
for i in $(seq 1 30); do
  if timeout 6 ssccli --sensor accelerometer 2>/dev/null | grep -q "Accelerometer sensor measurement"; then
    exit 0
  fi
  sleep 1
done
exit 0
EOS
chmod +x /usr/local/bin/wait-ssc
pkill -f wait-ssc 2>/dev/null
sleep 1
systemctl restart iio-sensor-proxy
sleep 2
systemctl is-active iio-sensor-proxy
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy HasAccelerometer 2>&1
systemctl is-active phosh
echo FIX5_DONE
