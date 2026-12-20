import pathlib, sys

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/drivers/gpu/drm/msm/dsi/dsi_manager.c')
s = p.read_text()

mark = 'gauguin_dsi_need_sw_reset'
if mark in s:
    print('already patched')
    sys.exit(0)

# 1) 增加标志
old = 'static bool gauguin_dsi_kept_on;\n'
new = ('static bool gauguin_dsi_kept_on;\n'
       '/* resume 后需要对 DSI 控制器做一次软复位（清 video engine 状态） */\n'
       'static bool gauguin_dsi_need_sw_reset;\n')
if old not in s:
    print('flag anchor not found')
    sys.exit(1)
s = s.replace(old, new, 1)

# 2) reset_kept_on 里置位
old2 = """	if (gauguin_dsi_kept_on) {
		pr_info("gauguin dsi keep on v1: reset kept_on for resume\\n");
		gauguin_dsi_kept_on = false;
	}"""
new2 = """	if (gauguin_dsi_kept_on) {
		pr_info("gauguin dsi keep on v1: reset kept_on for resume\\n");
		gauguin_dsi_kept_on = false;
		gauguin_dsi_need_sw_reset = true;
	}"""
if old2 not in s:
    print('reset fn anchor not found')
    sys.exit(1)
s = s.replace(old2, new2, 1)

# 3) pre_enable 里 enable host 之前做 sw reset
old3 = """	ret = msm_dsi_host_enable(host);
	if (ret) {
		pr_err("%s: enable host %d failed, %d\\n", __func__, id, ret);
		goto host_en_fail;
	}"""
new3 = """	if (gauguin_dsi_need_sw_reset) {
		gauguin_dsi_need_sw_reset = false;
		/*
		 * resume 后 controller 状态被挂起/复位，video engine 可能
		 * 仍阻塞 cmd engine，先软复位（与 msm_dsi_host_disable 相同）
		 * 否则 panel 的 DCS 命令会超时 -110。
		 */
		msm_dsi_host_disable(host);
		dev_info(&msm_dsi->pdev->dev,
			 "gauguin dsi keep on v1: sw reset before enable\\n");
	}

	ret = msm_dsi_host_enable(host);
	if (ret) {
		pr_err("%s: enable host %d failed, %d\\n", __func__, id, ret);
		goto host_en_fail;
	}"""
if old3 not in s:
    print('pre_enable anchor not found')
    sys.exit(1)
s = s.replace(old3, new3, 1)

p.write_text(s)
print('PATCHED_OK')
