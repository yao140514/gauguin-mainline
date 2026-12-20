#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== ssccli --help ==="
timeout 10 ssccli --help 2>&1 | head -30
echo "=== crash 总数 ==="
dmesg | grep -cE "sensor_process.*crash"
echo "=== ssccli 探测（可能耗时，10s 超时） ==="
timeout 20 ssccli --help 2>&1 | head -40
echo "---"
timeout 25 ssccli 2>&1 | head -40
echo SSCLI_TEST_DONE
'
echo RC=$?
