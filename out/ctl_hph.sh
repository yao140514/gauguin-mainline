#!/bin/sh
echo "=== grep HPHL ==="
amixer -c 0 scontrols 2>&1 | grep -i 'hphl'
echo "=== cget HPHL Switch ==="
amixer -c 0 cget name='HPHL Switch' 2>&1 | head -5
echo "=== cget HPHL ==="
amixer -c 0 cget name='HPHL' 2>&1 | head -8
echo "=== switch controls ==="
amixer -c 0 scontrols 2>&1 | grep -i 'switch' | head -20
echo "=== hph type ==="
amixer -c 0 cget name='HPH Type' 2>&1 | head -8
echo "=== RX HPH Mode ==="
amixer -c 0 cget name='RX HPH Mode' 2>&1 | head -14
echo "=== DONE ==="
