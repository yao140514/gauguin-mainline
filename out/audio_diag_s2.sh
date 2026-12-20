#!/bin/bash
echo "=== dmesg tail -50 ==="
dmesg | tail -50
echo
echo "=== dmesg wcd/swr/soundwire/q6 ==="
dmesg | grep -iE "wcd|swr|soundwire|q6afe|q6asm|q6routing|asoc" | tail -40
echo
echo "=== soundwire debugfs tree ==="
find /sys/kernel/debug/soundwire -maxdepth 3 2>/dev/null | head -60
echo
echo "=== kallsyms q6afe/q6asm trigger/prepare ==="
grep -iE "q6afe_dai|q6asm_dai|q6afe.*port|q6asm.*run|q6routing" /proc/kallsyms | head -50
echo
echo "=== wcd937x.h enum ch map ==="
grep -n "enum\|WCD937X_MAX" /home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.h 2>/dev/null | head
