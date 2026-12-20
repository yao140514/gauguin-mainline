echo "=== bearer 1"
mmcli -m 0 --bearer=1 2>&1 | sed -n 10,28p
echo "=== ip qmap"
ip addr show qmapmux0.0 | sed -n 1,6p
echo "=== ping gw"
ping -c 2 -W 4 -I qmapmux0.0 10.128.61.12 2>&1 | tail -2
echo "=== ping 223"
ping -c 3 -W 4 -I qmapmux0.0 223.5.5.5 2>&1 | tail -2
echo "=== dns ping"
ping -c 2 -W 4 -I qmapmux0.0 114.114.114.114 2>&1 | tail -2
echo "=== curl via qmap"
curl -s --max-time 8 --interface qmapmux0.0 -o /dev/null -w 'http=%{http_code}\n' http://223.5.5.5 2>&1 | tail -1
