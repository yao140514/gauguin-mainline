#!/bin/sh
# 抓取上次播放窗口的完整 dmesg（844.0~848.2s）
echo "=== dmesg window 844-849 ==="
dmesg | awk '/\[ *844\./,/\[ *849\./' | head -80
echo "=== boot q6afe errors context (11.6-11.8) ==="
dmesg | awk '/\[ *11\.6/,/\[ *11\.80/' | head -60
echo "=== count DSP errors by service ==="
dmesg | grep -c "qcom-q6afe.*DSP returned error"
echo "=== DONE ==="
