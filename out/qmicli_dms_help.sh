#!/bin/bash
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== qmicli --help-dms ==="
qmicli --help-dms 2>&1 | head -60
echo "=== dms-get-model ==="
qmicli -p -d qrtr://0 --dms-get-model 2>&1 | head -10
echo "=== dms-get-ids ==="
qmicli -p -d qrtr://0 --dms-get-ids 2>&1 | head -10
echo "=== uim-get-configuration ==="
qmicli -p -d qrtr://0 --uim-get-configuration 2>&1 | head -30
echo DMS_HELP_DONE
' 2>&1
echo "SCRIPT_RC=$?"
