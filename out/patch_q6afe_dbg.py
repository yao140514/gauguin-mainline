import pathlib, shutil

ROOT = pathlib.Path('/home/yao14/gauguin/linux-7.3.7')

# ---------- q6afe.c ----------
p = ROOT / 'sound/soc/qcom/qdsp6/q6afe.c'
bak = p.with_name(p.name + '.bak-q6dbg')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

old = '''	if (!cfg->active_channels_mask)
		dma_cfg->active_channels_mask = (1 << cfg->num_channels) - 1;
}'''
new = '''	if (!cfg->active_channels_mask)
		dma_cfg->active_channels_mask = (1 << cfg->num_channels) - 1;
	else
		dma_cfg->active_channels_mask = cfg->active_channels_mask;
	dev_info(port->afe->dev,
		 "Q6DMA prep id=0x%x rate=%u bw=%u fmt=%u ch=%u mask cfg=0x%x dma=0x%x\\n",
		 port->id, dma_cfg->sample_rate, dma_cfg->bit_width,
		 dma_cfg->data_format, dma_cfg->num_channels,
		 cfg->active_channels_mask, dma_cfg->active_channels_mask);
}'''
if 'Q6DMA prep' in s:
    print('q6afe.c already patched')
elif old in s:
    s = s.replace(old, new, 1)
    p.write_text(s)
    print('q6afe.c patched')
else:
    raise SystemExit('q6afe.c anchor NOT FOUND')

# ---------- q6afe-dai.c ----------
p2 = ROOT / 'sound/soc/qcom/qdsp6/q6afe-dai.c'
bak2 = p2.with_name(p2.name + '.bak-q6dbg')
if not bak2.exists():
    shutil.copy2(p2, bak2)
s2 = p2.read_text()

old2 = '''	cfg->bit_width = params_width(params);
	cfg->sample_rate = params_rate(params);
	cfg->num_channels = params_channels(params);

	return 0;
}'''
new2 = '''	cfg->bit_width = params_width(params);
	cfg->sample_rate = params_rate(params);
	cfg->num_channels = params_channels(params);

	dev_info(dai->dev, "Q6DMA hw id=%d rate=%u bw=%u ch=%u mask=0x%x\\n",
		 dai->id, cfg->sample_rate, cfg->bit_width,
		 cfg->num_channels, cfg->active_channels_mask);

	return 0;
}'''
if 'Q6DMA hw' in s2:
    print('q6afe-dai hw already patched')
elif old2 in s2:
    s2 = s2.replace(old2, new2, 1)
    print('q6afe-dai hw patched')
else:
    raise SystemExit('q6afe-dai.c hw anchor NOT FOUND')

old3 = '''	rc = q6afe_port_start(dai_data->port[dai->id]);
	if (rc < 0) {
		dev_err(dai->dev, "fail to start AFE port %x\\n", dai->id);
		return rc;
	}'''
new3 = '''	rc = q6afe_port_start(dai_data->port[dai->id]);
	dev_info(dai->dev, "Q6PREP id=%d start_rc=%d\\n", dai->id, rc);
	if (rc < 0) {
		dev_err(dai->dev, "fail to start AFE port %x\\n", dai->id);
		return rc;
	}'''
if 'Q6PREP' in s2:
    print('q6afe-dai prep already patched')
elif old3 in s2:
    s2 = s2.replace(old3, new3, 1)
    print('q6afe-dai prep patched')
else:
    raise SystemExit('q6afe-dai.c prep anchor NOT FOUND')
p2.write_text(s2)
print('DONE')
