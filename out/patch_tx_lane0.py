import pathlib, shutil

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts')
bak = p.with_name(p.name + '.bak-txlane')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

old = 'qcom,ports-lane-control = /bits/ 8 <0xff 0x00 0x01 0x00 0x01>;'
new = 'qcom,ports-lane-control = /bits/ 8 <0xff 0x00 0x00 0x00 0x01>;'
if new in s:
    print('already patched')
elif old in s:
    s = s.replace(old, new, 1)
    p.write_text(s)
    print('patched lane-control port3 -> 0')
else:
    raise SystemExit('ANCHOR NOT FOUND')
