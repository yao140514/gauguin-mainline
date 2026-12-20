import zipfile, re
z = zipfile.ZipFile('/home/yao14/gauguin/lineage24/src.zip')
base = 'android_kernel_xiaomi_gauguin-lineage-24.0/arch/arm64/boot/dts/vendor/qcom/'
d = z.read(base + 'gauguin-sm6350.dtsi').decode('utf-8', errors='replace').splitlines()
print("=== gauguin-sm6350.dtsi 675-720 ===")
for i in range(674, 720):
    print(f"{i+1}: {d[i]}")
print("=== gauguin-sm6350.dtsi 840-885 ===")
for i in range(839, min(885, len(d))):
    print(f"{i+1}: {d[i]}")
print("=== 全 vendor/qcom 搜 volume_down / resin ===")
names = [n for n in z.namelist() if n.startswith(base) and ('.dts' in n or '.dtsi' in n)]
for n in names:
    if n.endswith('/'):
        continue
    try:
        data = z.read(n).decode('utf-8', errors='replace')
    except Exception:
        continue
    for i, line in enumerate(data.splitlines(), 1):
        if re.search(r'volume_down|volume-down|vol_down|vol-down|"resin"|resin \{', line, re.I):
            print(f"{n.split('/')[-1]}:{i}: {line.strip()[:180]}")
