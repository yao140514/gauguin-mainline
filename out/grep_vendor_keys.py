import zipfile, re
z = zipfile.ZipFile('/home/yao14/gauguin/lineage24/src.zip')
base = 'android_kernel_xiaomi_gauguin-lineage-24.0/arch/arm64/boot/dts/vendor/qcom/'
names = set(z.namelist())
for f in ['gauguin-sm6350.dtsi', 'gauguin-sm6350-overlay.dts', 'gauguin-sm6350.dts', 'gauguin-pinctrl.dtsi', 'lagoon.dtsi', 'lagoon-pm.dtsi']:
    p = base + f
    if p not in names:
        print("MISSING", f)
        continue
    data = z.read(p).decode('utf-8', errors='replace')
    print(f"===== {f} ({len(data)} bytes) =====")
    for i, line in enumerate(data.splitlines(), 1):
        if re.search(r'key|volume|vol_up|vol_down|resin', line, re.I):
            print(f"{i}: {line.strip()[:200]}")
