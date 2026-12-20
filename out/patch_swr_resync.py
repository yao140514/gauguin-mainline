import pathlib, shutil

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c')
bak = p.with_name(p.name + '.bak-resync')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

old_inc = '''#include <sound/soc-dapm.h>
#include <sound/soc.h>
#include <sound/tlv.h>'''
new_inc = '''#include <sound/soc-dapm.h>
#include <sound/soc.h>
#include <sound/tlv.h>
#include <linux/soundwire/sdw.h>
#include <linux/soundwire/sdw_registers.h>'''
if 'sdw_registers.h' in s:
    print('include already')
elif old_inc in s:
    s = s.replace(old_inc, new_inc, 1)
    print('include added')
else:
    raise SystemExit('INC ANCHOR NOT FOUND')

old = '''	/* Enable BCS for Headset mic */
	if (event == SND_SOC_DAPM_PRE_PMU && strnstr(w->name, "ADC", sizeof("ADC")))
		if (w->shift == 1 && !use_amic3)
			set_bit(AMIC2_BCS_ENABLE, &wcd937x->status_mask);

	return 0;
}'''
new = '''	/* Enable BCS for Headset mic */
	if (event == SND_SOC_DAPM_PRE_PMU && strnstr(w->name, "ADC", sizeof("ADC")))
		if (w->shift == 1 && !use_amic3)
			set_bit(AMIC2_BCS_ENABLE, &wcd937x->status_mask);

	/*
	 * 模拟 vendor wcd937x_tx_swr_ctrl -> swr_slvdev_datapath_control：
	 * codec DAPM 上电（PRE_PMU）时把当前 TX 端口的 CHANNELEN 重新同步到双 bank。
	 */
	if (event == SND_SOC_DAPM_PRE_PMU && wcd937x->sdw_priv[AIF1_CAP]) {
		struct wcd937x_sdw_priv *wcd = wcd937x->sdw_priv[AIF1_CAP];
		int i;

		for (i = 0; i < WCD937X_MAX_SWR_PORTS; i++) {
			u8 mask = wcd->port_config[i].ch_mask;
			u8 num = wcd->port_config[i].num;

			if (!mask || !num)
				continue;
			sdw_write_no_pm(wcd->sdev, SDW_DPN_CHANNELEN_B0(num), mask);
			sdw_write_no_pm(wcd->sdev, SDW_DPN_CHANNELEN_B1(num), mask);
			pr_info("WCDFX resync port=%u mask=0x%x\\n", num, mask);
		}
	}

	return 0;
}'''
if 'WCDFX resync' in s:
    print('resync already')
elif old in s:
    s = s.replace(old, new, 1)
    p.write_text(s)
    print('resync patched')
else:
    raise SystemExit('BODY ANCHOR NOT FOUND')
print('DONE')
