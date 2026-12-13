#!/usr/bin/env python3
"""DSI 桥时序日志补丁（幂等）

在 dsi_manager.c 的 pre_enable/post_disable 中插入 dev_info，
用于确认面板 prepare/unprepare 与 DSI host 使能/关闭的先后顺序。

用法:
    python3 patch_dsi_trace.py <dsi_manager.c>
"""
import pathlib
import sys

MARK = "gauguin dsi trace"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "drivers/gpu/drm/msm/dsi/dsi_manager.c")
src = path.read_text()

if MARK in src:
    print("dsi trace already applied")
    sys.exit(0)

# pre_enable 入口
old = """	int ret;

	DBG("id=%d", id);

	/* Do nothing with the host if it is slave-DSI in case of bonded DSI */
	if (is_bonded_dsi && !IS_MASTER_DSI_LINK(id))
		return;

	ret = dsi_mgr_bridge_power_on(bridge);"""
new = """	int ret;

	DBG("id=%d", id);
	/* gauguin dsi trace */
	dev_info(&msm_dsi->pdev->dev, "DSI pre_enable: enter\\n");

	/* Do nothing with the host if it is slave-DSI in case of bonded DSI */
	if (is_bonded_dsi && !IS_MASTER_DSI_LINK(id))
		return;

	ret = dsi_mgr_bridge_power_on(bridge);"""
if old not in src:
    sys.exit("!! 找不到 pre_enable 入口")
src = src.replace(old, new, 1)

# pre_enable 成功返回前
old = """	if (is_bonded_dsi && msm_dsi1) {
		ret = msm_dsi_host_enable(msm_dsi1->host);
		if (ret) {
			pr_err("%s: enable host1 failed, %d\\n", __func__, ret);
			goto host1_en_fail;
		}
	}

	return;"""
new = """	if (is_bonded_dsi && msm_dsi1) {
		ret = msm_dsi_host_enable(msm_dsi1->host);
		if (ret) {
			pr_err("%s: enable host1 failed, %d\\n", __func__, ret);
			goto host1_en_fail;
		}
	}

	/* gauguin dsi trace */
	dev_info(&msm_dsi->pdev->dev, "DSI pre_enable: host enabled\\n");
	return;"""
if old not in src:
    sys.exit("!! 找不到 pre_enable 成功返回处")
src = src.replace(old, new, 1)

# post_disable 入口
old = """	DBG("id=%d", id);

	/*
	 * Do nothing with the host if it is slave-DSI in case of bonded DSI."""
new = """	DBG("id=%d", id);
	/* gauguin dsi trace */
	dev_info(&msm_dsi->pdev->dev, "DSI post_disable: enter\\n");

	/*
	 * Do nothing with the host if it is slave-DSI in case of bonded DSI."""
if old not in src:
    sys.exit("!! 找不到 post_disable 入口")
src = src.replace(old, new, 1)

# post_disable 结束前（关闭 PHY 之前）
old = """disable_phy:
	dsi_mgr_phy_disable(id);"""
new = """disable_phy:
	/* gauguin dsi trace */
	dev_info(&msm_dsi->pdev->dev, "DSI post_disable: phy off\\n");
	dsi_mgr_phy_disable(id);"""
if old not in src:
    sys.exit("!! 找不到 post_disable 的 disable_phy 标签")
src = src.replace(old, new, 1)

path.write_text(src)
print("dsi trace patch applied")
