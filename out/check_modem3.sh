#!/bin/sh
# 进一步诊断 modem DeviceNotReady（只读）
echo "=== dmesg modem/pil ==="
dmesg | grep -iE 'mpss|remoteproc1|modem|pil' | tail -20
echo "=== rmtfs journal ==="
journalctl -u rmtfs --no-pager -n 10 2>&1 | tail -10
echo "=== dms capabilities ==="
timeout 8 qmicli -d qrtr://0 --dms-get-capabilities 2>&1 | head -20
echo "=== dms get-model ==="
timeout 8 qmicli -d qrtr://0 --dms-get-model 2>&1 | head -10
echo "=== uim sim state ==="
timeout 8 qmicli -d qrtr://0 --uim-get-sim-state 2>&1 | head -15
echo "=== qrtr lookups modem-related ==="
timeout 5 qrtr-lookup 2>&1 | grep -iE 'wireless|dms|uim|device management|nas' | head -10
