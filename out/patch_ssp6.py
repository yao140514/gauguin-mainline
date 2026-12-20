import pathlib, shutil

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c')
bak = p.with_name(p.name + '.bak-ssp6')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

old = '''static u32 qcom_swrm_ssp_period(struct sdw_bus *bus)
{
	/*
	 * vendor 的 swrm_slvdev_datapath_control() 在使能 WCD 数据通路时把
	 * FRAME_CTRL 的 SSP_PERIOD 字段清 0（写 (period-1)=0）；此前按公式算出
	 * ssp=6/48 均与 vendor WCD 用例不符。这里直接返回 1 → 写 0。
	 */
	return 1;
}'''
new = '''static u32 qcom_swrm_ssp_period(struct sdw_bus *bus)
{
	struct qcom_swrm_ctrl *ctrl = to_qcom_sdw(bus);
	u32 row = bus->params.row;
	u32 col = bus->params.col;
	u32 period;

	/*
	 * 按 vendor swrm_get_ssp_period()：
	 *   ssp_period = (bus_clk * 2) / (rows * cols * frame_sync)
	 * bus_clk = lpass-rx-mclk/tx-mclk = 9.6MHz，frame_sync = 4000。
	 * 50x16 -> period 6 -> FRAME_CTRL.SSP_PERIOD 字段写 5。
	 */
	if (!row || !col)
		return 1;
	period = (9600000 * 2) / (row * col * 4000);
	if (!period)
		period = 1;
	return period;
}'''
if new in s:
    print('already patched ssp6')
elif old in s:
    s = s.replace(old, new, 1)
    p.write_text(s)
    print('patched ssp6')
else:
    raise SystemExit('ANCHOR NOT FOUND')
print('DONE')
