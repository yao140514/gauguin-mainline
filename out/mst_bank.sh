#!/bin/sh
MST=/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
echo "=== DP1 bank0/bank1 PORT_CTRL ==="
grep -E '^0x11(24|28|2c|30|34|38|3c|64|68|6c|70|74|78|7c):' "$MST"
echo "=== DP2 bank0/bank1 ==="
grep -E '^0x12(24|28|2c|64|68|6c):' "$MST"
echo "=== frame ctrl ==="
grep -E '^0x10(1c|5c):' "$MST"
echo "=== misc ==="
grep -E '^0x(000|004|008|00c|010|014|018|048|090|100|120|104|128|130):' "$MST"
