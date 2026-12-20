import zipfile
z = zipfile.ZipFile(r'/home/yao14/gauguin/lineage24/src.zip')
base = 'android_kernel_xiaomi_gauguin-lineage-24.0/'
w = 'arch/arm64/boot/dts/vendor/qcom/msm-audio-lpass.dtsi'
data = z.read(base + w).decode('utf-8', 'replace')
open('/home/yao14/gauguin/tmp/msm-audio-lpass.dtsi', 'w').write(data)
print(len(data), data.count('\n'))
import re
for i, line in enumerate(data.splitlines(), 1):
    if re.search(r'wcd937x|va_macro|wcd938x_codec|reset-gpios', line):
        print(i, line.strip()[:120])
