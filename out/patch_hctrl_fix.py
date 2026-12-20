import io, sys

p = '/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c'
s = io.open(p, encoding='utf-8').read()

# --- patch 1: HCTRL 使用 core 计算出的窗口 ---
old1 = """	if (pcfg->hstart != SWR_INVALID_PARAM && pcfg->hstop != SWR_INVALID_PARAM) {
		value = (pcfg->hstop << 4) | pcfg->hstart;
		ret = ctrl->reg_write(ctrl, reg, value);
	} else {
		value = (SWR_HSTOP_MAX_VAL << 4) | SWR_HSTART_MIN_VAL;
		ret = ctrl->reg_write(ctrl, reg, value);
	}

	if (ret)
		goto err;"""

new1 = """	if (pcfg->hstart != SWR_INVALID_PARAM && pcfg->hstop != SWR_INVALID_PARAM) {
		value = (pcfg->hstop << 4) | pcfg->hstart;
	} else if (params->hstart != SWR_INVALID_PARAM &&
		   params->hstop != SWR_INVALID_PARAM) {
		/*
		 * DTS 未指定 hstart/hstop 时使用 core 计算出的窗口。
		 * 原先退回 0xF0，在 SM7225 的 SWR 主控上会被丢弃，
		 * 读回 0，导致该端口数据窗口为 0（完全无声）。
		 */
		value = (params->hstop << 4) | params->hstart;
	} else {
		value = (SWR_HSTOP_MAX_VAL << 4) | SWR_HSTART_MIN_VAL;
	}

	dev_info(ctrl->dev, "SWRTP-HCTRL port=%d bank=%d value=0x%x\\n",
		 params->port_num, bank, value);

	ret = ctrl->reg_write(ctrl, reg, value);

	if (ret)
		goto err;"""

if old1 not in s:
    print('P1_NOT_FOUND')
    sys.exit(1)
s = s.replace(old1, new1, 1)

# --- patch 2: slave 侧不要用 INVALID 覆盖 core 算出的值 ---
old2 = """				p_rt->transport_params.hstart = pcfg->hstart;
				p_rt->transport_params.hstop = pcfg->hstop;"""

new2 = """				if (pcfg->hstart != SWR_INVALID_PARAM &&
				    pcfg->hstop != SWR_INVALID_PARAM) {
					p_rt->transport_params.hstart = pcfg->hstart;
					p_rt->transport_params.hstop = pcfg->hstop;
				}"""

if old2 not in s:
    print('P2_NOT_FOUND')
    sys.exit(1)
s = s.replace(old2, new2, 1)

io.open(p, 'w', encoding='utf-8').write(s)
print('PATCHED_OK')
