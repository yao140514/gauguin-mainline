#!/bin/bash
M=/sys/kernel/debug/soundwire/master-2-0
R="/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers"
pkill -f "aplay -D hw:0,0" 2>/dev/null; sleep 0.3
aplay -D hw:0,0 /tmp/long.wav >/tmp/one.log 2>&1 &
AP=$!
sleep 1.0
echo "=== slave registers (full) ==="
cat "$M/sdw:2:0:0217:010a:00:4/registers" 2>/dev/null | head -80
echo
echo "=== codec 3440-3460 ==="
grep -iE "^34[[:xdigit:]]{2}:" "$R" | awk '{print}' | tail -40
echo
echo "=== EAR path / gain ==="
grep -iE "^34(4[0-9a-f]|5[0-9a-f]):" "$R"
sleep 0.3
kill $AP 2>/dev/null
wait 2>/dev/null
