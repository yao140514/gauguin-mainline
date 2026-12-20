#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
qmicli --help-voice 2>&1 | head -40
echo QMICLI_HELP_VOICE_DONE
' 2>&1
echo "SCRIPT_RC=$?"
