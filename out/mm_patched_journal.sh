#!/bin/sh
echo "=== warnings / loc / nmea / start lines (last 3 min) ==="
journalctl -u ModemManager --no-pager --since "-3 minutes" 2>/dev/null | grep -nE "setup required NMEA|NMEA Types|set-nmea|get-nmea|Start|GeneralError|location|gps" | tail -40
echo "=== window around enable (last loc-related burst) ==="
journalctl -u ModemManager --no-pager --since "-3 minutes" 2>/dev/null | awk '/setting up location sources/,0' | head -160
echo "=== DONE ==="
