#!/bin/sh
# 抓取 MM debug 日志中 LOC 相关窗口
echo "=== loc lines with context ==="
journalctl -u ModemManager --no-pager --since "-15 minutes" 2>/dev/null | grep -nE 'service = "loc"|"loc"|LOC|NMEA|start GPS|Start GPS|GeneralError|46' | tail -30
echo "=== full window around start attempt ==="
journalctl -u ModemManager --no-pager --since "-15 minutes" 2>/dev/null | awk '/setting up location sources/,0' | head -180
echo "=== DONE ==="
