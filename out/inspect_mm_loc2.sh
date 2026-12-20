#!/bin/bash
set -e
cd /tmp/mm-src/src
echo "=== files ==="
grep -rn "setup required NMEA\|start GPS engine\|set_nmea_types\|loc_start" . | head -30
