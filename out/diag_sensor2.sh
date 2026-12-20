echo "=== ver: ssc strings count"
strings /usr/libexec/iio-sensor-proxy 2>/dev/null | grep -ci ssc
echo "=== dpkg status"
dpkg -s iio-sensor-proxy 2>&1 | head -2
echo "=== props"
busctl introspect net.hadess.SensorProxy /net/hadess/SensorProxy 2>&1 | grep -iE 'orient|accel' | head -8
echo "=== mon 6s"
timeout 6 monitor-sensor --accel 2>&1 | head -12
echo "=== phosh auto-rotate settings"
su - gauguin -c "gsettings get org.gnome.desktop.peripherals.touchscreen orientation-lock 2>/dev/null" 2>/dev/null
ls /usr/share/phosh/plugins 2>/dev/null | head
