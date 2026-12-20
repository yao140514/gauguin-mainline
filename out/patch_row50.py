import pathlib, shutil

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c')
bak = p.with_name(p.name + '.bak-row50')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

old = '''static const struct qcom_swrm_data swrm_v1_5_data = {
	/*
	 * vendor 4.19 的 swrm_slvdev_datapath_control()（WCD 录音/放音通路使能时）
	 * 把 SWR 帧切成 row=48(ROW field 0) / col=16(COL field 7) / ssp_period field=0：
	 *   value = (0<<ROW_SHFT) | (7<<COL_SHFT) | (0<<SSP_PERIOD_SHFT) = 0x7
	 * 主线上游默认 50 行与 vendor WCD 用例不一致，导致数据时隙错位。
	 */
	.default_rows = 48,
	.default_cols = 16,'''
new = '''static const struct qcom_swrm_data swrm_v1_5_data = {
	/* 与 kodiak/qcm6490 主线 v1.6 (upstream: 50/16, ssp 字段 0) 对齐 */
	.default_rows = 50,
	.default_cols = 16,'''
if new in s:
    print('already patched')
elif old in s:
    s = s.replace(old, new, 1)
    p.write_text(s)
    print('v1_5 rows 48 -> 50 (cols=16, ssp field 0 kept)')
else:
    raise SystemExit('ANCHOR NOT FOUND')
print('DONE')
