import pathlib, shutil

ROOT = pathlib.Path('/home/yao14/gauguin/linux-7.3.7')

# ---------- DTS: 恢复 swr2 为 upstream 默认 + tx-port-mapping <1 2 3 4> ----------
p = ROOT / 'arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts'
bak = p.with_name(p.name + '.bak-txup')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

pairs = [
('qcom,tx-port-mapping = <2 3 4 5>;', 'qcom,tx-port-mapping = <1 2 3 4>;'),
('qcom,ports-offset1 = /bits/ 8 <0xff 0x01 0x01 0x02 0x00>;',
 'qcom,ports-offset1 = /bits/ 8 <0xff 0x01 0x00 0x02 0x00>;'),
('qcom,ports-hstart = /bits/ 8 <0xff 0xff 0x00 0xff 0xff>;',
 'qcom,ports-hstart = /bits/ 8 <0xff 0xff 0xff 0xff 0xff>;'),
('qcom,ports-hstop = /bits/ 8 <0xff 0xff 0x0f 0xff 0xff>;',
 'qcom,ports-hstop = /bits/ 8 <0xff 0xff 0xff 0xff 0xff>;'),
]
for old, new in pairs:
    if new in s and old not in s:
        print('dts already:', new)
        continue
    if old not in s:
        raise SystemExit('DTS NOT FOUND: ' + old)
    s = s.replace(old, new, 1)
    print('dts patched:', new)
p.write_text(s)

# ---------- wcd937x-sdw.c: 去掉 slave HCTRL 写入 ----------
p2 = ROOT / 'sound/soc/codecs/wcd937x-sdw.c'
bak2 = p2.with_name(p2.name + '.bak-txhctrl2')
if not bak2.exists():
    shutil.copy2(p2, bak2)
s2 = p2.read_text()

new = '''		/* slave 侧 HCTRL：SIMPLE 端口 core 不写，需与主控窗口一致
		 * (HSTART=0, HSTOP=15 -> (0<<4)|15 = 0x0f) */
		sdw_write_no_pm(wcd->sdev,
				SDW_DPN_HCTRL_B0(port_config[i].num), 0x0f);
		sdw_write_no_pm(wcd->sdev,
				SDW_DPN_HCTRL_B1(port_config[i].num), 0x0f);
'''
if new in s2:
    s2 = s2.replace(new, '', 1)
    p2.write_text(s2)
    print('wcd937x-sdw HCTRL write removed')
else:
    print('wcd937x-sdw HCTRL write not present (ok)')
print('DONE')
