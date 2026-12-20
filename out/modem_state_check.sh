echo "=== MM"
mmcli -m 0 2>&1 | grep -E 'state:|access tech|operator|registration|packet service|bearer' | head -12
echo "=== IP"
ip -br addr | grep -iE 'qmap|rmnet'
echo "=== route"
ip route | head -8
echo "=== bearer"
mmcli -m 0 --list-bearers 2>&1 | head -5
