#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== qmicli --help 中 voice/call 相关 ==="
qmicli --help 2>&1 | grep -iE "voice|call" | head -20
echo "=== qrtr voice service ==="
qrtr-lookup 2>/dev/null | grep -i "voice"
echo QMICLI_VOICE_CHECK_DONE
' 2>&1
echo "SCRIPT_RC=$?"
