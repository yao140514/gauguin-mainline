import pathlib, shutil

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c')
bak = p.with_name(p.name + '.bak-frame48')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

# 1) v1.5 data: rows 48, cols 16（对齐 vendor swrm_slvdev_datapath_control 的 WCD 帧）
old = '''static const struct qcom_swrm_data swrm_v1_5_data = {
	.default_rows = 50,
	/*
	 * vendor 4.19 的 swrm_switch_frame_shape() 在 48k 模式（非 native）用
	 * rows=50 / cols=2（SWR_ROW_50 / SWR_MIN_COL），而非主线上游默认的 16 列。
	 * 50x16 帧下命令通道可通但音频数据时隙完全对不上（RX 无声、TX 无数据）。
	 */
	.default_cols = 2,'''
new = '''static const struct qcom_swrm_data swrm_v1_5_data = {
	/*
	 * vendor 4.19 的 swrm_slvdev_datapath_control()（WCD 录音/放音通路使能时）
	 * 把 SWR 帧切成 row=48(ROW field 0) / col=16(COL field 7) / ssp_period field=0：
	 *   value = (0<<ROW_SHFT) | (7<<COL_SHFT) | (0<<SSP_PERIOD_SHFT) = 0x7
	 * 主线上游默认 50 行与 vendor WCD 用例不一致，导致数据时隙错位。
	 */
	.default_rows = 48,
	.default_cols = 16,'''
if new in s:
    print('v1_5 data already')
elif old in s:
    s = s.replace(old, new, 1)
    print('v1_5 data -> rows=48 cols=16')
else:
    raise SystemExit('ANCHOR1 NOT FOUND')

# 2) ssp_period 返回 1（写 SSP_PERIOD 字段 0，与 vendor WCD datapath 一致）
old2 = '''static u32 qcom_swrm_ssp_period(struct sdw_bus *bus)
{
	u32 rows = bus->params.row ? bus->params.row : 50;
	u32 cols = bus->params.col ? bus->params.col : 16;
	u32 period;

	period = (DEFAULT_CLK_FREQ * 2) / (rows * cols * SWRM_FRAME_SYNC_SEL);

	return period ? period : 1;
}'''
new2 = '''static u32 qcom_swrm_ssp_period(struct sdw_bus *bus)
{
	/*
	 * vendor 的 swrm_slvdev_datapath_control() 在使能 WCD 数据通路时把
	 * FRAME_CTRL 的 SSP_PERIOD 字段清 0（写 (period-1)=0）；此前按公式算出
	 * ssp=6/48 均与 vendor WCD 用例不符。这里直接返回 1 → 写 0。
	 */
	return 1;
}'''
if new2 in s:
    print('ssp_period already')
elif old2 in s:
    s = s.replace(old2, new2, 1)
    print('ssp_period -> 1 (field 0)')
else:
    raise SystemExit('ANCHOR2 NOT FOUND')

p.write_text(s)
print('DONE')
