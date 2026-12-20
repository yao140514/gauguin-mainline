import pathlib, shutil

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts')
bak = p.with_name(p.name + '.bak-txmap3')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

pairs = [
('qcom,tx-port-mapping = <2 2 3 4>;', 'qcom,tx-port-mapping = <2 3 4 5>;'),
('qcom,ports-hstart = /bits/ 8 <0xff 0x00 0xff 0xff 0xff>;',
 'qcom,ports-hstart = /bits/ 8 <0xff 0xff 0xff 0xff 0xff>;'),
('qcom,ports-hstop = /bits/ 8 <0xff 0x01 0xff 0xff 0xff>;',
 'qcom,ports-hstop = /bits/ 8 <0xff 0xff 0xff 0xff 0xff>;'),
('qcom,ports-word-length = /bits/ 8 <0xff 0x01 0xff 0xff 0xff>;',
 'qcom,ports-word-length = /bits/ 8 <0xff 0xff 0xff 0xff 0xff>;'),
]
for old, new in pairs:
    if new in s and old not in s:
        print('already:', new)
        continue
    if old not in s:
        raise SystemExit('NOT FOUND: ' + old)
    s = s.replace(old, new, 1)
    print('patched:', new)
p.write_text(s)
print('DONE')
