#!/bin/sh
# 看 MM 日志 Start 失败前后 + MM 启动时 LOC client 分配
echo "=== full window after 'couldn't setup required NMEA traces' ==="
journalctl -u ModemManager --no-pager --since "-25 minutes" 2>/dev/null | awk '/couldn.t setup required NMEA traces/,0' | head -120
echo "=== allocation of loc client around MM start ==="
journalctl -u ModemManager --no-pager --since "-25 minutes" 2>/dev/null | grep -nE 'allocating new client|loc"|LOC|Got LOC|capabilit' | head -40
echo "=== DONE ==="
