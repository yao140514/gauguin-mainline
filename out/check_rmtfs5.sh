#!/bin/sh
# 看 rmtfs 二进制中的提示字符串（只读）
echo "=== strings about partitions ==="
strings /usr/bin/rmtfs 2>/dev/null | grep -iE 'partlabel|/boot|modem_fs|modemst|storage|slot' | head -30
echo "=== service source hint ==="
ls -la /usr/bin/rmtfs
