# gauguin DSI PLL 修复 v2：reset-release 后重写配置
#
# 现象链（由 DSI_PHY_DIAG 证据推导）：
#   1. dsi_10nm_phy_enable() 写 CMN_PLL_CNTRL=0x00（assert PLL core reset）
#   2. 之后 host_power_on 里的 clk_set_rate 写 DEC/FRAC/init_val —— 被 reset 屏蔽，丢失
#   3. vco_prepare 释放 reset（CMN_PLL_CNTRL=0x01）后寄存器被清空
#   4. vco_prepare 内 dsi_pll_10nm_vco_set_rate(hw, vco_current_rate, 0)
#      因 rate == vco_current_rate 直接 early-return，配置从未重写
#   5. lock 读 COMMON_STATUS_ONE bit0 永远为 0
#
# 修复：
#   A. 释放 reset 之后强制重写整份 PLL 配置（把 vco_current_rate 临时清 0 绕过 early-return）
#   B. lock 等待从 5ms 提高到 20ms（band-select 校准余量）
#   C. lock 失败时打印关键寄存器，便于后续迭代
import pathlib
import sys

target = sys.argv[1] if len(sys.argv) > 1 else "drivers/gpu/drm/msm/dsi/phy/dsi_phy_10nm.c"
p = pathlib.Path(target)
s = p.read_text()

MARK = "gauguin PLL reset-release rewrite"
if MARK in s:
    print("ALREADY PATCHED (v2)")
    sys.exit(0)

# ---------- A. reset 释放后重写配置 ----------
old_start = """	/* Start PLL */
	writel(0x01, pll_10nm->phy->base + REG_DSI_10nm_PHY_CMN_PLL_CNTRL);
"""
new_start = """	/* Start PLL */
	writel(0x01, pll_10nm->phy->base + REG_DSI_10nm_PHY_CMN_PLL_CNTRL);

	/*
	 * gauguin PLL reset-release rewrite:
	 * dsi_10nm_phy_enable() asserts the PLL core reset before the
	 * clock framework programs the divider registers, so everything
	 * written by vco_set_rate() before this point is lost.  Rewrite
	 * the full configuration now that the core is out of reset.
	 * Temporarily clearing vco_current_rate bypasses the
	 * rate == vco_current_rate early-return inside vco_set_rate().
	 */
	if (pll_10nm->vco_current_rate) {
		unsigned long cur = pll_10nm->vco_current_rate;

		pll_10nm->vco_current_rate = 0;
		rc = dsi_pll_10nm_vco_set_rate(hw, cur, 0);
		if (rc) {
			DRM_DEV_ERROR(dev,
				"PLL(%d) config rewrite failed, rc=%d\\n",
				pll_10nm->phy->id, rc);
			return rc;
		}
	}
"""
assert s.count(old_start) == 1, "start-PLL anchor count != 1"
s = s.replace(old_start, new_start, 1)

# ---------- B. 延长 lock 等待 ----------
old_to = "\tu32 const timeout_us = 5000;"
new_to = "\tu32 const timeout_us = 20000;"
assert s.count(old_to) == 1, "timeout anchor count != 1"
s = s.replace(old_to, new_to, 1)

# ---------- C. lock 失败诊断 ----------
old_err = """	if (rc)
		DRM_DEV_ERROR(dev, "DSI PLL(%d) lock failed, status=0x%08x\\n",
			      pll->phy->id, status);
"""
new_err = """	if (rc) {
		DRM_DEV_ERROR(dev, "DSI PLL(%d) lock failed, status=0x%08x\\n",
			      pll->phy->id, status);
		DRM_DEV_ERROR(dev,
			"DSI PLL DIAG: DEC=0x%02x FRAC_L=0x%02x FRAC_M=0x%02x FRAC_H=0x%02x OUTDIV=0x%02x GAIN=0x%02x\\n",
			readl(pll->phy->pll_base + REG_DSI_10nm_PHY_PLL_DECIMAL_DIV_START_1),
			readl(pll->phy->pll_base + REG_DSI_10nm_PHY_PLL_FRAC_DIV_START_LOW_1),
			readl(pll->phy->pll_base + REG_DSI_10nm_PHY_PLL_FRAC_DIV_START_MID_1),
			readl(pll->phy->pll_base + REG_DSI_10nm_PHY_PLL_FRAC_DIV_START_HIGH_1),
			readl(pll->phy->pll_base + REG_DSI_10nm_PHY_PLL_OUTDIV),
			readl(pll->phy->pll_base + 0x084));
	}
"""
assert s.count(old_err) == 1, "lock-error anchor count != 1"
s = s.replace(old_err, new_err, 1)

p.write_text(s)
print("PATCH v2 APPLIED")
print("rewrite block:", s.count(MARK))
print("timeout 20ms:", s.count("timeout_us = 20000"))
