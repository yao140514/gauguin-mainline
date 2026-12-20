import pathlib, shutil

ROOT = pathlib.Path('/home/yao14/gauguin/linux-7.3.7')

def patch(rel, pairs):
    p = ROOT / rel
    bak = p.with_name(p.name + '.bak-dbg2')
    if not bak.exists():
        shutil.copy2(p, bak)
    s = p.read_text()
    for old, new in pairs:
        if new in s and old not in s:
            print(rel, 'already patched')
            continue
        if old not in s:
            raise SystemExit(f'ANCHOR NOT FOUND in {rel}: {old[:60]!r}')
        s = s.replace(old, new, 1)
    p.write_text(s)
    print('patched', rel)

# 1) qcom.c: port_enable 打印
patch('drivers/soundwire/qcom.c', [(
'''	ctrl->reg_read(ctrl, reg, &val);

	if (enable_ch->enable)
		val |= (enable_ch->ch_mask << SWRM_DP_PORT_CTRL_EN_CHAN_SHFT);
	else
		val &= ~(0xff << SWRM_DP_PORT_CTRL_EN_CHAN_SHFT);

	return ctrl->reg_write(ctrl, reg, val);''',
'''	ctrl->reg_read(ctrl, reg, &val);

	{
		u32 before = val;

		if (enable_ch->enable)
			val |= (enable_ch->ch_mask << SWRM_DP_PORT_CTRL_EN_CHAN_SHFT);
		else
			val &= ~(0xff << SWRM_DP_PORT_CTRL_EN_CHAN_SHFT);
		dev_info(ctrl->dev, "SWRPE port=%d bank=%d en=%d ch_mask=0x%x reg=0x%x before=0x%x after=0x%x\\n",
			 enable_ch->port_num, bank, enable_ch->enable,
			 enable_ch->ch_mask, reg, before, val);
	}

	return ctrl->reg_write(ctrl, reg, val);'''
), (
'''				set_bit(pn, port_mask);
				pconfig[nports].num = pn;
				pconfig[nports].ch_mask = p_rt->ch_mask;
				nports++;''',
'''				set_bit(pn, port_mask);
				pconfig[nports].num = pn;
				pconfig[nports].ch_mask = p_rt->ch_mask;
				dev_info(ctrl->dev, "SPA dir=%d slave_port=%d p_rt->ch_mask=0x%x m_port_map=%u pn=%d nports=%d\\n",
					 direction, p_rt->num, p_rt->ch_mask, m_port, pn, nports);
				nports++;'''
), (
'''	sdw_stream_add_master(&ctrl->bus, &sconfig, pconfig,
			      nports, stream);

	return 0;''',
'''	{
		int __ret = sdw_stream_add_master(&ctrl->bus, &sconfig, pconfig,
						  nports, stream);
		dev_info(ctrl->dev, "SPA add_master ret=%d nports=%d\\n", __ret, nports);
	}

	return 0;'''
), (
'''				m_port = slave->m_port_map[p_rt->num];
				/* port config starts at offset 0 so -1 from actual port number */
				if (m_port)
					pcfg = &ctrl->pconfig[m_port];
				else
					pcfg = &ctrl->pconfig[i];''',
'''				m_port = slave->m_port_map[p_rt->num];
				/* port config starts at offset 0 so -1 from actual port number */
				if (m_port)
					pcfg = &ctrl->pconfig[m_port];
				else
					pcfg = &ctrl->pconfig[i];
				dev_info(ctrl->dev, "SWRCMP slave_port=%d m_port=%d pidx=%u pcfg{hs=%d,he=%d,si=%d,o1=%d,o2=%d,wl=%d} ch_mask=0x%x\\n",
					 p_rt->num, m_port, m_port ? m_port : i,
					 pcfg->hstart, pcfg->hstop, pcfg->si,
					 pcfg->off1, pcfg->off2, pcfg->word_length,
					 p_rt->ch_mask);'''
)])

# 2) wcd937x-sdw.c: hw_params 打印
patch('sound/soc/codecs/wcd937x-sdw.c', [(
'''	wcd->sconfig.bps = 1;
	wcd->sconfig.frame_rate = params_rate(params);
	wcd->sconfig.direction = wcd->is_tx ? SDW_DATA_DIR_TX : SDW_DATA_DIR_RX;
	wcd->sconfig.type = SDW_STREAM_PCM;''',
'''	wcd->sconfig.bps = 1;
	wcd->sconfig.frame_rate = params_rate(params);
	wcd->sconfig.direction = wcd->is_tx ? SDW_DATA_DIR_TX : SDW_DATA_DIR_RX;
	wcd->sconfig.type = SDW_STREAM_PCM;

	dev_info(&wcd->sdev->dev, "WCDHWP is_tx=%d active_ports=%d ch_count=%d rate=%d dir=%d\\n",
		 wcd->is_tx, wcd->active_ports, wcd->sconfig.ch_count,
		 wcd->sconfig.frame_rate, wcd->sconfig.direction);
	for (i = 0; i < wcd->active_ports; i++)
		dev_info(&wcd->sdev->dev, "WCDHWP port[%d] num=%d ch_mask=0x%x\\n",
			 i, port_config[i].num, port_config[i].ch_mask);'''
)])
print('DONE')
