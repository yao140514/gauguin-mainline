import zipfile, re
z = zipfile.ZipFile('/home/yao14/gauguin/lineage24/src.zip')
base = 'android_kernel_xiaomi_gauguin-lineage-24.0/arch/arm64/boot/dts/vendor/qcom/'
names = [n for n in z.namelist() if n.startswith(base) and n.split('/')[-1].lower().startswith('gauguin')]
print("gauguin files:", [n.split('/')[-1] for n in names if n.endswith(('.dts', '.dtsi'))])
pat = re.compile(r'icm40607|icm4|bu27030|bu27034|bu270|ak0991|ak09918|sensor|ssc|i2c_?[0-9]|qup', re.I)
for n in names:
    if not n.endswith(('.dts', '.dtsi')):
        continue
    data = z.read(n).decode('utf-8', errors='replace')
    for i, line in enumerate(data.splitlines(), 1):
        if pat.search(line):
            print(f"{n.split('/')[-1]}:{i}: {line.strip()[:160]}")
