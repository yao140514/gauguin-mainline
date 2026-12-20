import pathlib, shutil

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c')
bak = p.with_name(p.name + '.bak-f0')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

old = '''		list_for_each_entry(p_rt, &m_rt->port_list, port_node) {
			pcfg = &ctrl->pconfig[p_rt->num];
			p_rt->transport_params.port_num = p_rt->num;
			if (pcfg->word_length != SWR_INVALID_PARAM) {'''
new = '''		list_for_each_entry(p_rt, &m_rt->port_list, port_node) {
			pcfg = &ctrl->pconfig[p_rt->num];
			p_rt->transport_params.port_num = p_rt->num;
			/*
			 * DTS 未指定 hstart/hstop(0xff) 时按 vendor 默认写
			 * HCTRL=0xF0（HSTART=0, HSTOP=15 全窗口）；
			 * 主线上游会因 transport_params 初值 0 而误写 0x00。
			 */
			if (pcfg->hstart == SWR_INVALID_PARAM ||
			    pcfg->hstop == SWR_INVALID_PARAM) {
				p_rt->transport_params.hstart = SWR_INVALID_PARAM;
				p_rt->transport_params.hstop = SWR_INVALID_PARAM;
			}
			if (pcfg->word_length != SWR_INVALID_PARAM) {'''
if '全窗口' in s:
    print('already patched')
elif old in s:
    s = s.replace(old, new, 1)
    p.write_text(s)
    print('patched HCTRL default 0xF0')
else:
    raise SystemExit('ANCHOR NOT FOUND')
print('DONE')
