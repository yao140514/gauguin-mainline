#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
$SSH 'bash -s' < $WS/out/remote_wipe_data_reboot.sh
echo "rc=$?"
echo "=== wait & ping ==="
for i in 1 2 3 4 5 6; do
  sleep 5
  if ping -c 1 -W 1 192.168.0.56 >/dev/null 2>&1; then echo "ping ok at ${i}x5s"; else echo "no ping ${i}"; fi
done
echo RUN_WIPE_DONE
