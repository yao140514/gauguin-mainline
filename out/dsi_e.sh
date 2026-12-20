#!/bin/sh
echo "=== DSI boot log ==="
dmesg | grep -E 'dsi|panel|PLL|vco' | head -40
echo "=== err worker / rx ==="
dmesg | grep -E 'err_worker|Invalid response|cmd_rx' | head -10
echo "=== done ==="
