#!/bin/sh
echo "=== find nodes ==="
ls -d /proc/device-tree/soc@0/*soundwire* 2>/dev/null
for d in /proc/device-tree/soc@0/*soundwire*; do
	echo "--- node: $d"
	for f in hstart hstop offset1 sinterval-low word-length; do
		p="$d/qcom,ports-$f"
		if [ -e "$p" ]; then
			echo -n "  qcom,ports-$f: "
			od -An -tx1 "$p" | tr -d '\n'
			echo ""
		fi
	done
done
