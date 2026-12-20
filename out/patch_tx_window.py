import pathlib, sys

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts')
s = p.read_text()

# 只在 swr2 节点块内替换（定位 swr2 到 wcd937x_tx 之前的区间）
start = s.find('swr2: soundwire@3230000 {')
if start < 0:
    print('swr2 block not found')
    sys.exit(1)
end = s.find('swr3:', start)
if end < 0:
    end = s.find('wcd937x_tx:', start)
if end < 0:
    print('end anchor not found')
    sys.exit(1)

blk = s[start:end]
orig = blk

# port2 是数组第 2 项（index 1）
blk = blk.replace(
    'qcom,ports-hstart = /bits/ 8 <0xff 0xff 0xff 0xff 0xff>;',
    'qcom,ports-hstart = /bits/ 8 <0xff 0x00 0xff 0xff 0xff>;', 1)
blk = blk.replace(
    'qcom,ports-hstop = /bits/ 8 <0xff 0xff 0xff 0xff 0xff>;',
    'qcom,ports-hstop = /bits/ 8 <0xff 0x01 0xff 0xff 0xff>;', 1)
blk = blk.replace(
    'qcom,ports-word-length = /bits/ 8 <0xff 0xff 0xff 0xff 0xff>;',
    'qcom,ports-word-length = /bits/ 8 <0xff 0x01 0xff 0xff 0xff>;', 1)

if blk == orig:
    print('no change (already patched?)')
    sys.exit(1)

s = s[:start] + blk + s[end:]
p.write_text(s)
print('PATCHED OK')
