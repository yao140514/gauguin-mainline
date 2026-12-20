import io, sys

p = '/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts'
s = io.open(p, encoding='utf-8').read()

pairs = [
    ("qcom,ports-hstart = /bits/ 8 <0xff 0x03 0xff 0xff 0xff>;",
     "qcom,ports-hstart = /bits/ 8 <0x08 0x03 0xff 0xff 0xff>;"),
    ("qcom,ports-hstop = /bits/ 8 <0xff 0x06 0xff 0xff 0xff>;",
     "qcom,ports-hstop = /bits/ 8 <0x0b 0x06 0xff 0xff 0xff>;"),
]

for old, new in pairs:
    if old not in s:
        print('NOT_FOUND:', old)
        sys.exit(1)
    s = s.replace(old, new, 1)

io.open(p, 'w', encoding='utf-8').write(s)
print('PATCHED_OK')
