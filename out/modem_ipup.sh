echo "=== before"
ip addr show qmapmux0.0 | head -4
ip link set qmapmux0.0 up
ip addr add 10.147.116.251/29 dev qmapmux0.0 2>&1
ip link set qmapmux0.0 up
ip addr show qmapmux0.0 | head -6
echo "=== route via qmapmux"
ip route add default via 10.147.116.252 dev qmapmux0.0 metric 300 2>&1
ip route | grep -i qmap
echo "=== ping via qmapmux"
ping -c 2 -W 4 -I qmapmux0.0 223.5.5.5 2>&1 | tail -3
echo "=== test_mobile.py"
python3 /tmp/test_mobile.py 2>&1 | tail -4
