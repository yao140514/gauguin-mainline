import pathlib, shutil

ROOT = pathlib.Path('/home/yao14/gauguin/linux-7.3.7')

def backup(p, suffix):
    bak = p.with_name(p.name + suffix)
    if not bak.exists():
        shutil.copy2(p, bak)

# ---------- 1) q6asm-dai.c: event_handler 与 trigger 日志 ----------
p = ROOT / 'sound/soc/qcom/qdsp6/q6asm-dai.c'
backup(p, '.bak-q6log')
s = p.read_text()

old = '''	switch (opcode) {
	case ASM_CLIENT_EVENT_CMD_RUN_DONE:
		break;
	case ASM_CLIENT_EVENT_CMD_EOS_DONE:
		break;
	case ASM_CLIENT_EVENT_DATA_WRITE_DONE:
		snd_pcm_period_elapsed(substream);
		break;
	case ASM_CLIENT_EVENT_DATA_READ_DONE:
		snd_pcm_period_elapsed(substream);
		if (prtd->state == Q6ASM_STREAM_RUNNING)
			q6asm_read(prtd->audio_client, prtd->stream_id);

		break;
	default:
		break;
	}'''
new = '''	pr_info("Q6EV op=0x%x state=%d\\n", opcode, prtd->state);
	switch (opcode) {
	case ASM_CLIENT_EVENT_CMD_RUN_DONE:
		break;
	case ASM_CLIENT_EVENT_CMD_EOS_DONE:
		break;
	case ASM_CLIENT_EVENT_DATA_WRITE_DONE:
		snd_pcm_period_elapsed(substream);
		break;
	case ASM_CLIENT_EVENT_DATA_READ_DONE:
		snd_pcm_period_elapsed(substream);
		if (prtd->state == Q6ASM_STREAM_RUNNING)
			q6asm_read(prtd->audio_client, prtd->stream_id);

		break;
	default:
		break;
	}'''
if 'Q6EV op=' in s:
    print('q6asm-dai event already patched')
elif old in s:
    s = s.replace(old, new, 1)
    print('q6asm-dai event patched')
else:
    raise SystemExit('q6asm-dai event anchor NOT FOUND')

old2 = '''	switch (cmd) {
	case SNDRV_PCM_TRIGGER_START:
	case SNDRV_PCM_TRIGGER_RESUME:
	case SNDRV_PCM_TRIGGER_PAUSE_RELEASE:
		ret = q6asm_run_nowait(prtd->audio_client, prtd->stream_id,
				       0, 0, 0);
		break;'''
new2 = '''	dev_info(component->dev, "Q6TRIG cmd=%d state=%d\\n", cmd, prtd->state);
	switch (cmd) {
	case SNDRV_PCM_TRIGGER_START:
	case SNDRV_PCM_TRIGGER_RESUME:
	case SNDRV_PCM_TRIGGER_PAUSE_RELEASE:
		ret = q6asm_run_nowait(prtd->audio_client, prtd->stream_id,
				       0, 0, 0);
		break;'''
if 'Q6TRIG' in s:
    print('q6asm-dai trigger already patched')
elif old2 in s:
    s = s.replace(old2, new2, 1)
    print('q6asm-dai trigger patched')
else:
    raise SystemExit('q6asm-dai trigger anchor NOT FOUND')
p.write_text(s)

# ---------- 2) q6routing.c: stream_open 参数与 matrix_map 返回 ----------
p2 = ROOT / 'sound/soc/qcom/qdsp6/q6routing.c'
backup(p2, '.bak-q6log')
s2 = p2.read_text()

old3 = '''	payload.num_copps = 0; /* only RX needs to use payload */
	topology = NULL_COPP_TOPOLOGY;
	copp = q6adm_open(routing_data->dev, session->port_id,
			      session->path_type, session->sample_rate,
			      session->channels, topology, perf_mode,
			      session->bits_per_sample, 0, 0);'''
new3 = '''	payload.num_copps = 0; /* only RX needs to use payload */
	topology = NULL_COPP_TOPOLOGY;
	dev_info(routing_data->dev,
		 "Q6RT open port=%d path=%d rate=%d ch=%d bits=%d\\n",
		 session->port_id, session->path_type, session->sample_rate,
		 session->channels, session->bits_per_sample);
	copp = q6adm_open(routing_data->dev, session->port_id,
			      session->path_type, session->sample_rate,
			      session->channels, topology, perf_mode,
			      session->bits_per_sample, 0, 0);'''
if 'Q6RT open' in s2:
    print('q6routing open already patched')
elif old3 in s2:
    s2 = s2.replace(old3, new3, 1)
    print('q6routing open patched')
else:
    raise SystemExit('q6routing open anchor NOT FOUND')

old4 = '''	if (num_copps) {
		payload.num_copps = num_copps;
		payload.session_id = stream_id;
		q6adm_matrix_map(routing_data->dev, session->path_type,
				 payload, perf_mode);
	}'''
new4 = '''	if (num_copps) {
		int __ret;

		payload.num_copps = num_copps;
		payload.session_id = stream_id;
		__ret = q6adm_matrix_map(routing_data->dev, session->path_type,
					 payload, perf_mode);
		dev_info(routing_data->dev,
			 "Q6RT matrix ret=%d port=%d copps=%d\\n",
			 __ret, session->port_id, num_copps);
	}'''
if 'Q6RT matrix' in s2:
    print('q6routing matrix already patched')
elif old4 in s2:
    s2 = s2.replace(old4, new4, 1)
    print('q6routing matrix patched')
else:
    raise SystemExit('q6routing matrix anchor NOT FOUND')
p2.write_text(s2)

# ---------- 3) txmacro: tx_macro_enable_dec 日志 ----------
p3 = ROOT / 'sound/soc/codecs/lpass-tx-macro.c'
backup(p3, '.bak-q6log')
s3 = p3.read_text()
old5 = '''	struct tx_macro *tx = snd_soc_component_get_drvdata(component);

	decimator = w->shift;
	tx_vol_ctl_reg = CDC_TXn_TX_PATH_CTL(decimator);'''
new5 = '''	struct tx_macro *tx = snd_soc_component_get_drvdata(component);

	decimator = w->shift;
	dev_info(component->dev, "TXMDEC dec=%d ev=%d\\n", decimator, event);
	tx_vol_ctl_reg = CDC_TXn_TX_PATH_CTL(decimator);'''
if 'TXMDEC' in s3:
    print('txmacro enable_dec already patched')
elif old5 in s3:
    s3 = s3.replace(old5, new5, 1)
    print('txmacro enable_dec patched')
else:
    raise SystemExit('txmacro anchor NOT FOUND')
p3.write_text(s3)

# ---------- 4) DTS: swr2 1 -> 0（对齐 sm8250-mtp） ----------
p4 = ROOT / 'arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts'
backup(p4, '.bak-q6log')
s4 = p4.read_text()
old6 = 'sound-dai = <&wcd9370 1>, <&swr2 1>, <&txmacro 0>;'
new6 = 'sound-dai = <&wcd9370 1>, <&swr2 0>, <&txmacro 0>;'
if new6 in s4:
    print('dts swr2 0 already')
elif old6 in s4:
    s4 = s4.replace(old6, new6, 1)
    p4.write_text(s4)
    print('dts swr2 1 -> 0 patched')
else:
    raise SystemExit('dts swr2 anchor NOT FOUND')
print('DONE')
