import pathlib, shutil

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts')
bak = p.with_name(p.name + '.bak-dinfix')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

old = '''		qcom,din-ports = <6>;
		qcom,dout-ports = <1>;'''
new = '''		qcom,din-ports = <5>;
		qcom,dout-ports = <0>;'''
if new in s and old not in s:
    print('already')
elif old in s:
    s = s.replace(old, new, 1)
    p.write_text(s)
    print('swr2 din/dout back to 5/0 (keep tx-port-mapping=<2 2 3 4>)')
else:
    raise SystemExit('NOT FOUND')
