import io, sys

p = '/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c'
s = io.open(p, encoding='utf-8').read()

old = """	reg = SWRM_DPn_PORT_CTRL_BANK(offset, params->port_num, bank);

	pcfg = &ctrl->pconfig[params->port_num];

	value = pcfg->off1 << SWRM_DP_PORT_CTRL_OFFSET1_SHFT;"""

new = """	reg = SWRM_DPn_PORT_CTRL_BANK(offset, params->port_num, bank);

	pcfg = &ctrl->pconfig[params->port_num];

	dev_info(ctrl->dev,
		 "SWRTP port=%d bank=%d reg=0x%x pcfg{hs=%d,he=%d,si=%d,o1=%d,o2=%d,wl=%d} params{hs=%d,he=%d}\\n",
		 params->port_num, bank, reg,
		 pcfg->hstart, pcfg->hstop, pcfg->si,
		 pcfg->off1, pcfg->off2, pcfg->word_length,
		 params->hstart, params->hstop);

	value = pcfg->off1 << SWRM_DP_PORT_CTRL_OFFSET1_SHFT;"""

if old not in s:
    print('PATTERN_NOT_FOUND')
    sys.exit(1)

s = s.replace(old, new, 1)
io.open(p, 'w', encoding='utf-8').write(s)
print('PATCHED_OK')
