echo "=== hexagonrpcd cmdlines"
ps -eo pid,args | grep hexagonrpcd | grep -v grep
echo "=== sensorspd unit ExecStart"
grep ExecStart /etc/systemd/system/hexagonrpcd-adsp-sensorspd.service /etc/systemd/system/hexagonrpcd-adsp-rootpd.service
echo "=== overlay"
ls -lad /var/lib/hexagonrpcd/overlay 2>&1
echo "=== phosh orient strings"
strings /usr/libexec/phosh 2>/dev/null | grep -iE 'orientation|rotate' | head -12
echo "=== phosh phoc ini"
cat /usr/share/phosh/phoc.ini 2>/dev/null | head -20
echo "=== iio conf"
ls /etc/iio-sensor-proxy.conf 2>/dev/null && cat /etc/iio-sensor-proxy.conf
echo "=== accel raw via ssccli"
timeout 5 ssccli --sensor accelerometer 2>&1 | tail -1
