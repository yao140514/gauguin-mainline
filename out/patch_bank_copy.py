#!/usr/bin/env python3
# 给 wcd937x_sdw_hw_params 补上 vendor 的 swrm_copy_data_port_config 行为：
# 让 slave 的 CHANNELEN 在 bank0 与 bank1 都写入，避免主控切 bank 后通道使能为 0。
import shutil, sys

P = "/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x-sdw.c"
BAK = P + ".bak-bank"

shutil.copy2(P, BAK)
print("backup ->", BAK)

src = open(P, encoding="utf-8").read()

old_decl = """	struct sdw_port_config port_config[WCD937X_MAX_SWR_PORTS];
	unsigned long ch_mask;
	int i, j;
"""
new_decl = """	struct sdw_port_config port_config[WCD937X_MAX_SWR_PORTS];
	unsigned long ch_mask;
	int i, j, ret;
"""
assert src.count(old_decl) == 1, "decl 匹配数异常"
src = src.replace(old_decl, new_decl)

old_tail = """	wcd->sconfig.type = SDW_STREAM_PCM;

	return sdw_stream_add_slave(wcd->sdev, &wcd->sconfig,
				    &port_config[0], wcd->active_ports,
				    wcd->sruntime);
}
"""
new_tail = """	wcd->sconfig.type = SDW_STREAM_PCM;

	ret = sdw_stream_add_slave(wcd->sdev, &wcd->sconfig,
				   &port_config[0], wcd->active_ports,
				   wcd->sruntime);
	if (ret)
		return ret;

	/*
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
}
"""
assert src.count(old_tail) == 1, "tail 匹配数异常"
src = src.replace(old_tail, new_tail)

open(P, "w", encoding="utf-8").write(src)
print("patched OK")
