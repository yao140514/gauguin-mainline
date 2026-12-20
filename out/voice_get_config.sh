#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== voice-get-config ==="
qmicli -p -d qrtr://0 --voice-get-config 2>&1 | head -30
echo VOICE_CFG_DONE
' 2>&1
echo "SCRIPT_RC=$?"
