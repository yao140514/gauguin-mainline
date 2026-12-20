#!/bin/sh
# 列出 SPMI 设备的 compatible
for d in /sys/bus/spmi/devices/0-*; do
	name=$(basename "$d")
	comp=$(cat "$d/of_node/compatible" 2>/dev/null | tr '\0' ' ')
	echo "$name : $comp"
done
