#!/bin/bash
M=/sys/kernel/debug/soundwire/master-2-0
pkill -f "aplay -D hw:0,0" 2>/dev/null; sleep 0.3
aplay -D hw:0,0 /tmp/long.wav >/dev/null 2>&1 &
AP=$!
sleep 1.0
echo "=== master SWRM port ctrl regs (0x1124 port1 bank0, 0x1164 bank1) ==="
grep -iE "^0x(1124|1128|1164|1224|1264):" "$M/qualcomm-sdw/qualcomm-registers"
echo "=== master comp cfg / status ==="
grep -iE "^0x(000|004|008|014|100|104|108|10c|110|114|118|11c|120):" "$M/qualcomm-sdw/qualcomm-registers"
echo
echo "=== slave DP1 full block ==="
awk '/^DP1$/,/^DP10$/' "$M/sdw:2:0:0217:010a:00:4/registers" | head -30
kill $AP 2>/dev/null; wait 2>/dev/null
