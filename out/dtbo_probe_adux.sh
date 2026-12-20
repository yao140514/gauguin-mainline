#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== 提取 dtbo 分区 ==="
dd if=/dev/sde45 of=/tmp/dtbo.img bs=1M status=none
ls -la /tmp/dtbo.img
xxd -l 32 /tmp/dtbo.img
echo "=== strings 搜 adux/proximity ==="
strings -t d /tmp/dtbo.img | grep -iE "adux|proximity|pollux|castor" | head -20
echo "=== dtc 是否有 ==="
which dtc || echo no-dtc
echo DTBO_PROBE_DONE
'
echo RC=$?
