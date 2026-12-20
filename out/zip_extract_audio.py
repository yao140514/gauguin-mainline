import zipfile
z = zipfile.ZipFile(r'/home/yao14/gauguin/lineage24/src.zip')
base = 'android_kernel_xiaomi_gauguin-lineage-24.0/'
want = [
    'arch/arm64/boot/dts/vendor/qcom/gauguin-audio-overlay.dtsi',
    'arch/arm64/boot/dts/vendor/qcom/lagoon-audio.dtsi',
    'arch/arm64/boot/dts/vendor/qcom/lagoon-lpi.dtsi',
]
for w in want:
    data = z.read(base + w).decode('utf-8', 'replace')
    out = '/tmp/' + w.split('/')[-1]
    open(out, 'w').write(data)
    print(w, len(data), '->', out)
