#!/bin/bash
echo "=== 设备：qrtr 中 sensor/ssc 服务 ==="
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
qrtr-lookup 2>/dev/null | grep -iE "sensor|ssc|sam" | head -10
echo "--- /sys/bus/i2c/devices ---"
ls /sys/bus/i2c/devices/ 2>/dev/null
echo ---
ls /sys/class/i2c-dev/ 2>/dev/null
echo SSC_CHECK_DEV_DONE
' 2>&1
echo "=== 下游源码中 ssc-sensors / sensors 节点 ==="
python3 - <<'EOF'
import zipfile, re
z = zipfile.ZipFile('/home/yao14/gauguin/lineage24/src.zip')
base = 'android_kernel_xiaomi_gauguin-lineage-24.0/arch/arm64/boot/dts/vendor/qcom/'
names = [n for n in z.namelist() if n.startswith(base) and n.endswith(('.dts', '.dtsi'))]
pat = re.compile(r'msm-ssc-sensors|sensors\s*\{|sensor_message|sns_|sensor_information|sensor-client', re.I)
for n in names:
    try:
        data = z.read(n).decode('utf-8', errors='replace')
    except Exception:
        continue
    hits = [(i+1, l.strip()[:140]) for i, l in enumerate(data.splitlines()) if pat.search(l)]
    if hits:
        print(f"--- {n.split('/')[-1]} ---")
        for i, l in hits[:8]:
            print(f"  {i}: {l}")
EOF
echo SENSOR_SSC_DONE
