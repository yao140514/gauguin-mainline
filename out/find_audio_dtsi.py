import zipfile
z = zipfile.ZipFile(r'/home/yao14/gauguin/lineage24/src.zip')
for n in z.namelist():
    if 'dts/vendor/qcom/' not in n or not n.endswith('.dtsi'):
        continue
    try:
        data = z.read(n).decode('utf-8', 'ignore')
    except Exception:
        continue
    if 'wcd937x' in data or 'va_macro' in data or '0x3370000' in data:
        print('===', n.split('/')[-1], len(data))
