echo "=== phosh proc"
pgrep -a phosh | head -3; pgrep -a phoc | head -2
echo "=== journal orient/sensor (boot)"
journalctl -b --no-pager 2>/dev/null | grep -iE 'orient|accel|iio|sensor' | tail -20
echo "=== gsettings (gauguin)"
su - gauguin -c "gsettings get org.gnome.desktop.peripherals.touchscreen orientation-lock" 2>&1
su - gauguin -c "gsettings list-recursively sm.puri.phosh 2>/dev/null" 2>&1 | head -20
echo "=== iio log"
journalctl -u iio-sensor-proxy -b --no-pager 2>&1 | tail -12
echo "=== sensor state"
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy AccelerometerOrientation 2>&1
busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy net.hadess.SensorProxy AccelerometerTilt 2>&1
echo "=== phoc"
ls /etc/phosh 2>/dev/null; cat /etc/phosh/phoc.ini 2>/dev/null | head -12
