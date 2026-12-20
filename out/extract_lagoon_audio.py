import zipfile
z = zipfile.ZipFile(r'/home/yao14/gauguin/lineage24/src.zip')
base = 'android_kernel_xiaomi_gauguin-lineage-24.0/'
w = 'arch/arm64/boot/dts/vendor/qcom/lagoon-audio-overlay.dtsi'
data = z.read(base + w).decode('utf-8', 'replace')
open('/home/yao14/gauguin/tmp/lagoon-audio-overlay.dtsi', 'w').write(data)
print(len(data))
