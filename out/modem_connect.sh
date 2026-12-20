echo "=== bearers help"
mmcli --help 2>&1 | grep -i bearer | head -6
echo "=== simple-connect"
mmcli -m 0 --simple-connect="apn=ctnet" 2>&1 | tail -6
sleep 8
echo "=== state"
mmcli -m 0 2>&1 | grep -E 'state:|access tech|operator name|signal quality'
echo "=== ip"
ip -br addr | grep -iE 'qmap|rmnet'
echo "=== route"
ip route | grep -iE 'qmap|rmnet|default' | head -6
