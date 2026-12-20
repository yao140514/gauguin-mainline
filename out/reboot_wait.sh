#!/bin/bash
ssh -o StrictHostKeyChecking=no root@192.168.0.56 'sync; reboot' >/dev/null 2>&1
sleep 50
for i in $(seq 1 24); do
    r=$(ssh -o ConnectTimeout=4 -o StrictHostKeyChecking=no root@192.168.0.56 'uname -rv' 2>/dev/null)
    if [ -n "$r" ]; then
        echo "ALIVE"
        echo "$r"
        exit 0
    fi
    sleep 5
done
echo "TIMEOUT"
exit 1
