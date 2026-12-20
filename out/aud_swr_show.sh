#!/bin/sh
# 显示 SWR master/slave 播放时关键寄存器
echo "=== master play: 0x100-0x220 ==="
grep -E "^0x1[0-9a-f]{2}:|^0x2[0-9a-f]{2}:" /tmp/swr_play.txt | head -50
echo "=== master play: 0x1000-0x1300 nonzero ==="
grep -E "^0x1[0-9a-f]{3}:" /tmp/swr_play.txt | grep -v ": 0x00$" | head -60
echo "=== master idle: 0x1000-0x1300 nonzero ==="
grep -E "^0x1[0-9a-f]{3}:" /tmp/swr_idle.txt | grep -v ": 0x00$" | head -60
echo "=== slave2 play full ==="
cat /tmp/sdw2_play.txt | head -140
echo "=== DONE ==="
