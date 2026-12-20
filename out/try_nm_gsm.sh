echo "=== disconnect mmcli bearer"
mmcli -m 0 --simple-disconnect 2>&1 | tail -2
sleep 2
echo "=== add nm gsm connection"
nmcli connection add type gsm ifname qrtr0 con-name ctnet apn ctnet 2>&1 | tail -2
nmcli connection modify ctnet connection.autoconnect yes 2>&1
echo "=== up ctnet"
nmcli connection up ctnet 2>&1 | tail -3
sleep 8
echo "=== device status"
nmcli device status 2>&1 | head -12
echo "=== general"
nmcli general status 2>&1
echo "=== ip/route"
ip -br addr | grep -iE 'qmap|rmnet'
ip route | grep -E 'qmap|default'
echo "=== mm state"
mmcli -m 0 2>&1 | grep -E 'state:|access tech'
