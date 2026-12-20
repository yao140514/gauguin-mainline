import pathlib, shutil

ROOT = pathlib.Path('/home/yao14/gauguin/linux-7.3.7')

# ---------- DTS ----------
p = ROOT / 'arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts'
bak = p.with_name(p.name + '.bak-txhctrl')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

pairs = [
('qcom,ports-offset1 = /bits/ 8 <0xff 0x01 0x00 0x02 0x00>;',
 'qcom,ports-offset1 = /bits/ 8 <0xff 0x01 0x01 0x02 0x00>;'),
('qcom,ports-hstart = /bits/ 8 <0xff 0xff 0xff 0xff 0xff>;',
 'qcom,ports-hstart = /bits/ 8 <0xff 0xff 0x00 0xff 0xff>;'),
('qcom,ports-hstop = /bits/ 8 <0xff 0xff 0xff 0xff 0xff>;',
 'qcom,ports-hstop = /bits/ 8 <0xff 0xff 0x0f 0xff 0xff>;'),
('qcom,ports-lane-control = /bits/ 8 <0xff 0x00 0x00 0x00 0x01>;',
 'qcom,ports-lane-control = /bits/ 8 <0xff 0x00 0x01 0x00 0x01>;'),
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

# ---------- wcd937x-sdw.c: slave HCTRL ----------
p2 = ROOT / 'sound/soc/codecs/wcd937x-sdw.c'
bak2 = p2.with_name(p2.name + '.bak-txhctrl')
if not bak2.exists():
    shutil.copy2(p2, bak2)
s2 = p2.read_text()

old = '''		sdw_write_no_pm(wcd->sdev,
				SDW_DPN_CHANNELEN_B1(port_config[i].num),
				(u8)ch_mask);
	}'''
new = '''		sdw_write_no_pm(wcd->sdev,
				SDW_DPN_CHANNELEN_B1(port_config[i].num),
				(u8)ch_mask);
		/* slave 侧 HCTRL：SIMPLE 端口 core 不写，需与主控窗口一致
		 * (HSTART=0, HSTOP=15 -> (0<<4)|15 = 0x0f) */
		sdw_write_no_pm(wcd->sdev,
				SDW_DPN_HCTRL_B0(port_config[i].num), 0x0f);
		sdw_write_no_pm(wcd->sdev,
				SDW_DPN_HCTRL_B1(port_config[i].num), 0x0f);
	}'''
if 'SDW_DPN_HCTRL_B0' in s2:
    print('wcd937x-sdw already patched')
elif old in s2:
    s2 = s2.replace(old, new, 1)
    p2.write_text(s2)
    print('wcd937x-sdw HCTRL patched')
else:
    raise SystemExit('wcd937x-sdw anchor NOT FOUND')
print('DONE')
