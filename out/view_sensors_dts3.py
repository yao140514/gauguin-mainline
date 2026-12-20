import zipfile
z = zipfile.ZipFile('/home/yao14/gauguin/lineage24/src.zip')
base = 'android_kernel_xiaomi_gauguin-lineage-24.0/arch/arm64/boot/dts/vendor/qcom/'
names = z.namelist()
print("=== 文件名含 sens 的 dts ===")
for n in names:
    if n.startswith(base) and 'sens' in n.split('/')[-1].lower():
        print("  ", n)

g = z.read(base + 'gauguin-sm6350.dtsi').decode('utf-8', errors='replace').splitlines()
def show(a, b, label):
    print(f"=== gauguin-sm6350.dtsi {a}-{b} ({label}) ===")
    for i in range(a-1, min(b, len(g))):
        print(f"{i+1}: {g[i]}")
show(215, 260, 'qupv3_se10_i2c')
show(590, 640, 'qupv3_se7_i2c')
show(725, 760, 'sensor board-sensor')
show(830, 870, 'qupv3_se9_spi')
show(925, 1010, 'qupv3_se8_i2c')
