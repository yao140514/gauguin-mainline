#!/bin/sh
echo "=== SWR-FRAME / HCTRL ==="
dmesg | grep -E 'SWR-FRAME|SWRTP-HCTRL' | head -8
echo "=== FRAME_CTRL ==="
grep -E '^0x(101c|105c):' /sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers
