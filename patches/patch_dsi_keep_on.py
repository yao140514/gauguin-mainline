#!/usr/bin/env python3
"""保持 DSI host/PHY 常开（不做 post_disable 拆除）

在 dsi_manager.c 中：
  - post_disable 里把 host/PHY 全部保活（跳过关闭），并置标志
  - 之后的 pre_enable 直接返回（host 从未关闭）

目的：DPMS 关屏时不再复位 DSI 控制器，使面板在唤醒阶段的 DCS 命令
（0x11/0x29）仍然可用；配合面板驱动的正常 sleep-out/初始化流程。

用法:
    python3 patch_dsi_keep_on.py <dsi_manager.c>
"""
import pathlib
import sys

MARK = "gauguin dsi keep on v1"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "drivers/gpu/drm/msm/dsi/dsi_manager.c")
src = path.read_text()

if MARK in src:
    print("dsi keep-on already applied")
    sys.exit(0)

# 1) 定义保活标志
old = "static void dsi_mgr_bridge_pre_enable(struct drm_bridge *bridge,"
new = ("/* " + MARK + " */\nstatic bool gauguin_dsi_kept_on;\n\n"
       "static void dsi_mgr_bridge_pre_enable(struct drm_bridge *bridge,")
if old not in src:
    sys.exit("!! 找不到 pre_enable 定义")
src = src.replace(old, new, 1)

# 2) pre_enable 直接返回
old = """	int ret;

	DBG("id=%d", id);

	/* Do nothing with the host if it is slave-DSI in case of bonded DSI */"""
new = ("""	int ret;

	/* """ + MARK + """ */
	if (gauguin_dsi_kept_on) {
		dev_info(&msm_dsi->pdev->dev, "DSI pre_enable: kept on, skip\\n");
		return;
	}

	DBG("id=%d", id);

	/* Do nothing with the host if it is slave-DSI in case of bonded DSI */""")
if old not in src:
    sys.exit("!! 找不到 pre_enable 入口")
src = src.replace(old, new, 1)

# 3) post_disable 跳过全部拆除
old = """	int ret;

	DBG("id=%d", id);

	/*
	 * Do nothing with the host if it is slave-DSI in case of bonded DSI."""
new = ("""	int ret;

	/* """ + MARK + """: never tear down DSI host/PHY */
	dev_info(&msm_dsi->pdev->dev, "DSI post_disable: kept on, skip\\n");
	gauguin_dsi_kept_on = true;
	return;

	DBG("id=%d", id);

	/*
	 * Do nothing with the host if it is slave-DSI in case of bonded DSI.""")
if old not in src:
    sys.exit("!! 找不到 post_disable 入口")
src = src.replace(old, new, 1)

path.write_text(src)
print("dsi keep-on patch applied")
