echo "=== link/addr qmapmux0.0"
ip addr show qmapmux0.0 2>&1 | head -12
echo "=== bearer 0"
mmcli -m 0 --bearer=0 2>&1 | sed -n 1,40p
echo "=== bearer 1"
mmcli -m 0 --bearer=1 2>&1 | sed -n 1,25p
echo "=== all bears"
mmcli -m 0 --list-bearers 2>&1 | head -6
ls /sys/class/net/
echo "=== mm state"
mmcli -m 0 2>&1 | grep -E 'state:|packet service'
