#!/usr/bin/env python3
"""DSI PHY/PLL 时钟与锁状态日志（幂等）

在 dsi_phy_10nm.c 中加入：
  1. phy_enable 时打印 bitclk/escclk 请求值
  2. vco_prepare 时打印当前 vco 目标频率
  3. PLL 锁定时打印状态寄存器（失败已有报错）

用于判断 DPMS 重新使能时时钟请求/PLL 是否与开机一致。

用法:
    python3 patch_dsi_clock_trace.py <dsi_phy_10nm.c>
"""
import pathlib
import sys

MARK = "gauguin dsi clock trace"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "drivers/gpu/drm/msm/dsi/phy/dsi_phy_10nm.c")
src = path.read_text()

if MARK in src:
    print("dsi clock trace already applied")
    sys.exit(0)

# 1) phy_enable 打印时钟请求
old = """	if (msm_dsi_dphy_timing_calc_v3(timing, clk_req)) {"""
new = """	/* gauguin dsi clock trace */
	dev_info(&phy->pdev->dev, "DSI PHY enable: bitclk=%lu escclk=%lu\\n",
		 clk_req->bitclk_rate, clk_req->escclk_rate);
	if (msm_dsi_dphy_timing_calc_v3(timing, clk_req)) {"""
if old not in src:
    sys.exit("!! 找不到 dphy_timing_calc_v3 调用")
src = src.replace(old, new, 1)

# 2) vco_prepare 打印目标频率
old = """	struct dsi_pll_10nm *pll_10nm = to_pll_10nm(hw);
	struct device *dev = &pll_10nm->phy->pdev->dev;
	int rc;

	dsi_pll_enable_pll_bias(pll_10nm);"""
new = """	struct dsi_pll_10nm *pll_10nm = to_pll_10nm(hw);
	struct device *dev = &pll_10nm->phy->pdev->dev;
	int rc;

	/* gauguin dsi clock trace */
	dev_info(dev, "PLL vco_prepare: current_rate=%lu\\n",
		 pll_10nm->vco_current_rate);
	dsi_pll_enable_pll_bias(pll_10nm);"""
if old not in src:
    sys.exit("!! 找不到 vco_prepare 入口")
src = src.replace(old, new, 1)

# 3) 锁定成功时打印状态
old = """			readl(pll->phy->pll_base + 0x084));
	}

	return rc;
}"""
new = """			readl(pll->phy->pll_base + 0x084));
	} else {
		/* gauguin dsi clock trace */
		dev_info(dev, "DSI PLL(%d) locked, status=0x%08x\\n",
			 pll->phy->id, status);
	}

	return rc;
}"""
if old not in src:
    sys.exit("!! 找不到 lock_status 尾部")
src = src.replace(old, new, 1)

path.write_text(src)
print("dsi clock trace applied")
