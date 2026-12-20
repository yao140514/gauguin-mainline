import pathlib, shutil

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts')
bak = p.with_name(p.name + '.bak-dinport2')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

pairs = [
# 1) swr2 使用硬件真实端口数：dout=1 (port1=RXD 输出)、din=6 (port2..7=TXD 输入)
('''		qcom,din-ports = <5>;
		qcom,dout-ports = <0>;''',
 '''		qcom,din-ports = <6>;
		qcom,dout-ports = <1>;'''),
# 2) swr2 pconfig 恢复上游默认（port1 留 0xff；port2 = si=1/o1=1/o2=0/lane=0）
('qcom,ports-sinterval-low = /bits/ 8 <0x01 0x01 0x01 0x03 0x03>;',
 'qcom,ports-sinterval-low = /bits/ 8 <0xff 0x01 0x01 0x03 0x03>;'),
('qcom,ports-offset1 = /bits/ 8 <0x01 0x01 0x00 0x02 0x00>;',
 'qcom,ports-offset1 = /bits/ 8 <0xff 0x01 0x00 0x02 0x00>;'),
('qcom,ports-offset2 = /bits/ 8 <0x00 0x00 0x00 0x00 0x00>;',
 'qcom,ports-offset2 = /bits/ 8 <0xff 0x00 0x00 0x00 0x00>;'),
('qcom,ports-lane-control = /bits/ 8 <0x00 0x00 0x01 0x00 0x01>;',
 'qcom,ports-lane-control = /bits/ 8 <0xff 0x00 0x01 0x00 0x01>;'),
# 3) slave port2 (ADC2/3) -> master port 2（DIN 端口 1）
('qcom,tx-port-mapping = <1 1 2 3>;', 'qcom,tx-port-mapping = <2 2 3 4>;'),
# 4) dout=1 时 swr2 dai[0] 为 playback，capture 从 dai[1] 开始
('sound-dai = <&wcd9370 1>, <&swr2 0>, <&txmacro 0>;',
 'sound-dai = <&wcd9370 1>, <&swr2 1>, <&txmacro 0>;'),
]
for old, new in pairs:
    if new in s and old not in s:
        print('already:', new.splitlines()[0].strip())
        continue
    if old not in s:
        raise SystemExit('NOT FOUND: ' + old[:60])
    s = s.replace(old, new, 1)
    print('patched:', new.splitlines()[0].strip())
p.write_text(s)
print('DONE')
