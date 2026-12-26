#!/bin/bash
for i in $(seq 1 15); do
  if ping -c 1 -W 1 192.168.0.56 >/dev/null 2>&1; then echo "PING_OK at $i"; exit 0; fi
  sleep 3
done
echo STILL_OFFLINE
