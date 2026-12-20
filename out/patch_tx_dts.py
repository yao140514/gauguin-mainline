import pathlib, sys

# ---------- DTS ----------
p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts')
s = p.read_text()
changed = False

old_routing = '''	audio-routing = "IN1_HPHL", "HPHL_OUT",
			"IN2_HPHR", "HPHR_OUT",
			"IN3_AUX", "AUX_OUT";'''
new_routing = '''	audio-routing = "IN1_HPHL", "HPHL_OUT",
			"IN2_HPHR", "HPHR_OUT",
			"IN3_AUX", "AUX_OUT",
			"AMIC1", "MIC BIAS1",
			"AMIC2", "MIC BIAS2",
			"AMIC3", "MIC BIAS3",
			"TX SWR_ADC0", "ADC1_OUTPUT",
			"TX SWR_ADC2", "ADC2_OUTPUT",
			"TX SWR_ADC3", "ADC3_OUTPUT";'''

if 'TX SWR_ADC2' in s:
    print('dts routing: already patched')
elif old_routing in s:
    s = s.replace(old_routing, new_routing, 1)
    changed = True
    print('dts routing: patched')
else:
    print('dts routing: anchor NOT FOUND')
    sys.exit(1)

old_map = 'qcom,tx-port-mapping = <1 1 2 3>;'
new_map = 'qcom,tx-port-mapping = <2 2 3 4>;'
if new_map in s:
    print('dts tx-port-mapping: already patched')
elif old_map in s:
    s = s.replace(old_map, new_map, 1)
    changed = True
    print('dts tx-port-mapping: patched')
else:
    print('dts tx-port-mapping: anchor NOT FOUND')
    sys.exit(1)

if changed:
    p.write_text(s)

# ---------- wcd937x-sdw.c: ADC3 ch_mask ----------
p2 = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x-sdw.c')
s2 = p2.read_text()
old_adc = '''	WCD_SDW_CH(WCD937X_ADC2, WCD937X_ADC_2_3_PORT, BIT(0)),
	WCD_SDW_CH(WCD937X_ADC3, WCD937X_ADC_2_3_PORT, BIT(0)),'''
new_adc = '''	WCD_SDW_CH(WCD937X_ADC2, WCD937X_ADC_2_3_PORT, BIT(0)),
	WCD_SDW_CH(WCD937X_ADC3, WCD937X_ADC_2_3_PORT, BIT(1)),'''
if new_adc in s2:
    print('wcd937x-sdw ADC3: already patched')
elif old_adc in s2:
    s2 = s2.replace(old_adc, new_adc, 1)
    p2.write_text(s2)
    print('wcd937x-sdw ADC3: patched')
else:
    print('wcd937x-sdw ADC3: anchor NOT FOUND')

print('DONE')
