import zipfile, re
z = zipfile.ZipFile('/home/yao14/gauguin/lineage24/src.zip')
names = z.namelist()
print("=== 文件名含传感器型号 ===")
for n in names:
    fn = n.split('/')[-1].lower()
    if any(k in fn for k in ('icm40', 'icm4', 'bu2703', 'bu27028', 'ak099', 'ak09')):
        print("  ", n)

pat = re.compile(r'icm40607|icm42607|bu27030|bu27034|ak09918|ak09915|ak0991|sns_i2c|ssc_sensor', re.I)
print("=== dts/dtsi 内容命中 ===")
count = 0
for n in names:
    if not n.endswith(('.dts', '.dtsi')):
        continue
    if '/arch/arm64/boot/dts/vendor/qcom/' not in n:
        continue
    try:
        data = z.read(n).decode('utf-8', errors='replace')
    except Exception:
        continue
    lines = data.splitlines()
    hits = [(i+1, l.strip()[:160]) for i, l in enumerate(lines) if pat.search(l)]
    if hits:
        print(f"--- {n.split('/')[-1]} ({len(hits)}) ---")
        for i, l in hits[:12]:
            print(f"  {i}: {l}")
        count += 1
print("files with hits:", count)
