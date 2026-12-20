import pathlib, shutil

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c')
bak = p.with_name(p.name + '.bak-hctrl0')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

old = '''			/*
			 * DTS 未指定 hstart/hstop(0xff) 时按 vendor 默认写
			 * HCTRL=0xF0（HSTART=0, HSTOP=15 全窗口）；
			 * 主线上游会因 transport_params 初值 0 而误写 0x00。
			 */
			if (pcfg->hstart == SWR_INVALID_PARAM ||
			    pcfg->hstop == SWR_INVALID_PARAM) {
				p_rt->transport_params.hstart = SWR_INVALID_PARAM;
				p_rt->transport_params.hstop = SWR_INVALID_PARAM;
			}
'''
if old in s:
    s = s.replace(old, '', 1)
    p.write_text(s)
    print('reverted HCTRL f0 patch -> back to upstream 0x00')
else:
    print('f0 patch not present (already reverted)')
print('DONE')
