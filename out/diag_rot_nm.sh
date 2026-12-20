echo "=== nmcli general"
nmcli general status 2>&1
echo "=== nmcli device"
nmcli device status 2>&1 | head -12
echo "=== NM conf.d"
grep -r . /etc/NetworkManager/conf.d/ 2>/dev/null | head -20
echo "=== NM connectivity/qmap logs"
journalctl -u NetworkManager -b --no-pager 2>&1 | grep -iE 'connectivity|qmap|wwan|ipa|unmanaged|managed|modem' | tail -20
echo "=== route"
ip route
echo "=== gsettings orientation-lock"
su - gauguin -c "gsettings get org.gnome.desktop.peripherals.touchscreen:/org/gnome/desktop/peripherals/touchscreen/ orientation-lock" 2>&1
su - gauguin -c "gsettings list-recursively org.gnome.desktop.peripherals.touchscreen:/org/gnome/desktop/peripherals/touchscreen/" 2>&1 | head -8
echo "=== phosh service/orient logs"
journalctl -b -u phosh --no-pager 2>&1 | tail -15
echo "=== iio claims"
journalctl -b --no-pager 2>&1 | grep -iE 'iio-sensor|ClaimAccelerometer|orientation' | tail -8
