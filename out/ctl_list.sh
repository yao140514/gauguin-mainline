#!/bin/sh
echo "=== channels ==="
amixer -c 0 scontrols 2>&1 | grep -i 'channel'
echo "=== comp ==="
amixer -c 0 scontrols 2>&1 | grep -i 'comp'
echo "=== hph ==="
amixer -c 0 scontrols 2>&1 | grep -i 'hph'
echo "=== rx macro mux ==="
amixer -c 0 scontrols 2>&1 | grep -i 'RX_MACRO'
echo "=== total ==="
amixer -c 0 scontrols 2>&1 | wc -l
