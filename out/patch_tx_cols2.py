import pathlib, shutil

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c')
bak = p.with_name(p.name + '.bak-cols2')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

old = '''static const struct qcom_swrm_data swrm_v1_5_data = {
	.default_rows = 50,
	.default_cols = 16,'''
new = '''static const struct qcom_swrm_data swrm_v1_5_data = {
	.default_rows = 50,
	/*
	 * vendor 4.19 的 swrm_switch_frame_shape() 在 48k 模式（非 native）用
	 * rows=50 / cols=2（SWR_ROW_50 / SWR_MIN_COL），而非主线上游默认的 16 列。
	 * 50x16 帧下命令通道可通但音频数据时隙完全对不上（RX 无声、TX 无数据）。
	 */
	.default_cols = 2,'''
if new in s:
    print('already patched')
elif old in s:
    s = s.replace(old, new, 1)
    p.write_text(s)
    print('patched swrm_v1_5_data.default_cols 16 -> 2')
else:
    raise SystemExit('ANCHOR NOT FOUND')
print('DONE')
