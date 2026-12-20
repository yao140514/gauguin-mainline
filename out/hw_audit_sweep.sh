#!/bin/bash
for i in $(seq 2 254); do
  ping -c1 -W1 192.168.0.$i >/dev/null 2>&1 && echo "up 192.168.0.$i" &
done
wait
echo "--- neigh ---"
ip neigh show dev eth0 | head -40
