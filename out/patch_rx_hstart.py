import pathlib, shutil

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts')
bak = p.with_name(p.name + '.bak-rxhstart')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

# swr1 (RX master) port1(HPH_L/R) hstart/hstop 曾被改成 0x08/0x0b；
# 上游 sm8250.dtsi / kodiak.dtsi(wcd9370) / vendor rx_frame_params_default 均为
# 0xff(无效→HCTRL=0xF0 全窗口)。恢复之。
old1 = 'qcom,ports-hstart = /bits/ 8 <0x08 0x03 0xff 0xff 0xff>;'
new1 = 'qcom,ports-hstart = /bits/ 8 <0xff 0x03 0xff 0xff 0xff>;'
old2 = 'qcom,ports-hstop = /bits/ 8 <0x0b 0x06 0xff 0xff 0xff>;'
new2 = 'qcom,ports-hstop = /bits/ 8 <0xff 0x06 0xff 0xff 0xff>;'

n1 = s.count(old1)
n2 = s.count(old2)
if n1 == 1:
    s = s.replace(old1, new1)
if n2 == 1:
    s = s.replace(old2, new2)
p.write_text(s)
print('replaced hstart=%d hstop=%d' % (n1, n2))
print('DONE')
