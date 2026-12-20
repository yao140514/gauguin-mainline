import zipfile, re
z = zipfile.ZipFile(r'/home/yao14/gauguin/lineage24/src.zip')
base = 'android_kernel_xiaomi_gauguin-lineage-24.0/'
for w in ['arch/arm64/boot/dts/vendor/qcom/gauguin-sm6350.dtsi',
          'arch/arm64/boot/dts/vendor/qcom/gauguin-sm6350.dts',
          'arch/arm64/boot/dts/vendor/qcom/lagoon-audio-overlay.dtsi']:
    try:
        data = z.read(base + w).decode('utf-8', 'replace')
    except KeyError:
        print('MISSING', w); continue
    print('===', w, len(data))
    for i, line in enumerate(data.splitlines(), 1):
        if re.search(r'(aw8|wcd93|wsa8|swr|sound|mi2s|bolero|lpass|spkr)', line, re.I):
            print(f'{i}: {line.strip()[:140]}')
