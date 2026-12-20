import pathlib, shutil

ROOT = pathlib.Path('/home/yao14/gauguin/linux-7.3.7')

def backup(p, suffix):
    bak = p.with_name(p.name + suffix)
    if not bak.exists():
        shutil.copy2(p, bak)

# ---------- 1) DTS ----------
p = ROOT / 'arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts'
backup(p, '.bak-txref')
s = p.read_text()

pairs = [
# swr2 port1 配置为有效 ADC 参数（参考 qcm6490-idp wcd937x 与 kodiak 风格）
('qcom,ports-sinterval-low = /bits/ 8 <0xff 0x01 0x01 0x03 0x03>;',
 'qcom,ports-sinterval-low = /bits/ 8 <0x01 0x01 0x01 0x03 0x03>;'),
('qcom,ports-offset1 = /bits/ 8 <0xff 0x01 0x00 0x02 0x00>;',
 'qcom,ports-offset1 = /bits/ 8 <0x01 0x01 0x00 0x02 0x00>;'),
('qcom,ports-offset2 = /bits/ 8 <0xff 0x00 0x00 0x00 0x00>;',
 'qcom,ports-offset2 = /bits/ 8 <0x00 0x00 0x00 0x00 0x00>;'),
('qcom,ports-lane-control = /bits/ 8 <0xff 0x00 0x01 0x00 0x01>;',
 'qcom,ports-lane-control = /bits/ 8 <0x00 0x00 0x01 0x00 0x01>;'),
# tx-port-mapping 恢复 qcm6490-idp wcd937x 的参考值
('qcom,tx-port-mapping = <1 2 3 4>;', 'qcom,tx-port-mapping = <1 1 2 3>;'),
# audio-routing: ADC2_OUTPUT -> TX SWR_ADC1（qcm6490-idp 参考）
('''			"TX SWR_ADC0", "ADC1_OUTPUT",
			"TX SWR_ADC2", "ADC2_OUTPUT",
			"TX SWR_ADC3", "ADC3_OUTPUT";''',
 '''			"TX SWR_ADC0", "ADC1_OUTPUT",
			"TX SWR_ADC1", "ADC2_OUTPUT";'''),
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

# ---------- 2) wcd937x-sdw.c: 去掉 CHANNELEN 双写补丁 ----------
p2 = ROOT / 'sound/soc/codecs/wcd937x-sdw.c'
backup(p2, '.bak-nochan')
s2 = p2.read_text()
old2 = '''	/*
	 * 对齐 vendor 的 swrm_copy_data_port_config 行为：
	 * 主控在 bank0/bank1 之间乒乓切换，而 core 只写当前 bank 的
	 * CHANNELEN。切到另一个 bank 后 slave 通道使能为 0，数据会被
	 * 直接丢弃（表现为完全无声），因此两个 bank 都写一份。
	 */
	for (i = 0; i < wcd->active_ports; i++) {
		ch_mask = port_config[i].ch_mask;
		if (!ch_mask)
			continue;

		sdw_write_no_pm(wcd->sdev,
				SDW_DPN_CHANNELEN_B0(port_config[i].num),
				(u8)ch_mask);
		sdw_write_no_pm(wcd->sdev,
				SDW_DPN_CHANNELEN_B1(port_config[i].num),
				(u8)ch_mask);
	}

	return 0;
}'''
new2 = '''	return 0;
}'''
if old2 in s2:
    s2 = s2.replace(old2, new2, 1)
    p2.write_text(s2)
    print('wcd937x-sdw CHANNELEN patch removed')
else:
    print('wcd937x-sdw CHANNELEN patch not present (ok)')

# ---------- 3) sm8250.c: BE hw_params fixup 不再强制 2ch ----------
p3 = ROOT / 'sound/soc/qcom/sm8250.c'
backup(p3, '.bak-nochfix')
s3 = p3.read_text()
old3 = '''	rate->min = rate->max = 48000;
	channels->min = channels->max = 2;
	snd_mask_set_format(fmt, SNDRV_PCM_FORMAT_S16_LE);'''
new3 = '''	rate->min = rate->max = 48000;
	/* 不强制 BE 通道数：允许 1ch 捕获（WCD937x 单路 ADC） */
	snd_mask_set_format(fmt, SNDRV_PCM_FORMAT_S16_LE);'''
if new3 in s3:
    print('sm8250 fixup already patched')
elif old3 in s3:
    s3 = s3.replace(old3, new3, 1)
    p3.write_text(s3)
    print('sm8250 fixup patched (channels no longer forced)')
else:
    raise SystemExit('sm8250.c anchor NOT FOUND')
print('DONE')
