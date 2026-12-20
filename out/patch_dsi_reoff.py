import pathlib, sys

p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/drivers/gpu/drm/msm/dsi/dsi_manager.c')
s = p.read_text()

mark = 'full power_off before re-enable'
if mark in s:
    print('already patched')
    sys.exit(0)

old = """	ret = dsi_mgr_bridge_power_on(bridge);
	if (ret) {
		dev_err(&msm_dsi->pdev->dev, "Power on failed: %d\\n", ret);
		return;
	}

	if (gauguin_dsi_need_sw_reset) {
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

	ret = msm_dsi_host_enable(host);"""

new = """	if (gauguin_dsi_need_sw_reset) {
		gauguin_dsi_need_sw_reset = false;
		/*
		 * resume 后 controller/PHY 状态已被挂起清掉，而 keep-on hack
		 * 跳过了 post_disable 的 power_off（DSI 时钟/PLL 的 prepare
		 * 引用计数没有归零，resume 时 clk_prepare 不会再触发 PLL
		 * 重新锁定）。先完整关一次 host+PHY，下面 power_on 才会重新
		 * 准备时钟、重锁 PLL，panel 的 DCS 命令才能发出去。
		 */
		dev_info(&msm_dsi->pdev->dev,
			 "gauguin dsi keep on v1: full power_off before re-enable\\n");
		dsi_mgr_bridge_power_off(bridge);
	}

	ret = dsi_mgr_bridge_power_on(bridge);
	if (ret) {
		dev_err(&msm_dsi->pdev->dev, "Power on failed: %d\\n", ret);
		return;
	}

	ret = msm_dsi_host_enable(host);"""

if old not in s:
    print('pattern NOT FOUND')
    sys.exit(1)

s = s.replace(old, new, 1)
p.write_text(s)
print('PATCHED_OK')
