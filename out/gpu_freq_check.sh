#!/bin/bash
# GPU 频率/devfreq 与 CPU 状态检查
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== devfreq 设备 ==="
ls /sys/class/devfreq/ 2>/dev/null
for d in /sys/class/devfreq/*; do
  echo "--- $(basename $d) name=$(cat $d/name 2>/dev/null)"
  echo "cur=$(cat $d/cur_freq 2>/dev/null) min=$(cat $d/min_freq 2>/dev/null) max=$(cat $d/max_freq 2>/dev/null) gov=$(cat $d/governor 2>/dev/null)"
  echo "avail=$(cat $d/available_frequencies 2>/dev/null)"
done
echo "=== GPU 设备 ==="
ls /sys/devices/platform/soc@0/3d00000.gpu/ 2>/dev/null
cat /sys/devices/platform/soc@0/3d00000.gpu/power/runtime_status 2>/dev/null
echo "=== CPU cpufreq ==="
for p in /sys/devices/system/cpu/cpufreq/policy*; do
  echo "$(basename $p): cur=$(cat $p/scaling_cur_freq 2>/dev/null) gov=$(cat $p/scaling_governor 2>/dev/null) avail=$(cat $p/scaling_available_frequencies 2>/dev/null | cut -c1-120)"
done
echo "=== load/top ==="
uptime
top -bn1 2>/dev/null | head -16
echo "=== dmesg adreno/opp/devfreq ==="
dmesg | grep -iE "adreno|gpu|opp|devfreq" | head -20
echo GPU_FREQ_DONE
' 2>&1
echo "SCRIPT_RC=$?"
