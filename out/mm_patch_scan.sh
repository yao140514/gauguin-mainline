#!/bin/bash
set -u
cd /home/yao14/gauguin/tmp/mm-src/src
F=mm-shared-qmi.c
echo "=== find the LOAD funcs that timeout on indications ==="
grep -n "Failed to receive indication" $F | head
echo "=== servers (get_server) area ==="
grep -n "get_server\|loc_location_get_server\|load_assistance_data_servers\|server_indication" $F | head -30
echo "=== predicted orbits area ==="
grep -n "get_predicted_orbits\|loc_location_get_predicted_orbits_data_source\|load_supported_assistance_data" $F | head -30
