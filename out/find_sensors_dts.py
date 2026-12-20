import zipfile, re
z = zipfile.ZipFile('/home/yao14/gauguin/lineage24/src.zip')
base = 'android_kernel_xiaomi_gauguin-lineage-24.0/arch/arm64/boot/dts/vendor/qcom/'
names = [n for n in z.namelist() if n.startswith(base) and (n.endswith('.dts') or n.endswith('.dtsi'))]
pat = re.compile(r'icm4|icm40607|bu270|ak099|ak09|sensor|ssc|lpi|mag_|proximity|light', re.I)
for n in names:
    try:
        data = z.read(n).decode('utf-8', errors='replace')
    except Exception:
        continue
    hits = []
    for i, line in enumerate(data.splitlines(), 1):
        if pat.search(line):
            hits.append(f"{i}: {line.strip()[:150]}")
    if hits and ('gauguin' in n.lower() or 'sensor' in n.lower() or 'lpi' in n.lower()):
        print(f"===== {n.split('/')[-1]} ({len(hits)} hits) =====")
        for h in hits[:40]:
            print(h)
