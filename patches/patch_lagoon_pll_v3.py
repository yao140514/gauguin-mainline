# gauguin DSI PLL 诊断 v3：逐步探针 + 显式 lock 轮询 + 零速率兜底
#
# v2 日志矛盾：vco_prepare 返回耗时 < 0.2ms，但 lock 超时为 20ms，
# 且没有任何错误打印 -> 说明根本没走到 lock 等待，或 lock 立即"成功"。
# 最大嫌疑：pll_10nm->vco_current_rate == 0，导致
#   - dsi_pll_10nm_vco_set_rate(hw, 0, 0) 命中 rate==current 直接 return 0
#   - v2 的重写块 if (vco_current_rate) 被整块跳过 -> 配置从未写入
#
# 本补丁只增强可观测性，不改判定逻辑：
#   1. 入口 / set_rate 后 / start 后 各打印一次
#   2. vco_current_rate 为 0 时兜底取 clk_hw_get_rate(hw)，再不行用 min_pll_rate
#   3. lock 检查改成显式 20 次 x 1ms 轮询，每次打印 status 与 DEC
import pathlib
import sys

target = sys.argv[1] if len(sys.argv) > 1 else "drivers/gpu/drm/msm/dsi/phy/dsi_phy_10nm.c"
p = pathlib.Path(target)
s = p.read_text()

MARK = "DSI_PLL_DBG: enter vco_prepare"
if MARK in s:
    print("ALREADY PATCHED (v3)")
    sys.exit(0)

# ---------- 1. 入口打印 + 零速率兜底 ----------
old_enter = """	dsi_pll_enable_pll_bias(pll_10nm);
	if (pll_10nm->slave)
		dsi_pll_enable_pll_bias(pll_10nm->slave);
"""
new_enter = """	pr_info("DSI_PLL_DBG: enter vco_prepare cur=%lu\\n",
		pll_10nm->vco_current_rate);
	if (!pll_10nm->vco_current_rate) {
		unsigned long r = clk_hw_get_rate(hw);

		pr_warn("DSI_PLL_DBG: vco_current_rate==0, clk_hw_get_rate=%lu\\n", r);
		pll_10nm->vco_current_rate =
			r ? r : pll_10nm->phy->cfg->min_pll_rate;
	}

	dsi_pll_enable_pll_bias(pll_10nm);
	if (pll_10nm->slave)
		dsi_pll_enable_pll_bias(pll_10nm->slave);
"""
assert s.count(old_enter) == 1, "enter anchor != 1"
s = s.replace(old_enter, new_enter, 1)

# ---------- 2. set_rate 之后打印 ----------
old_sr = """	rc = dsi_pll_10nm_vco_set_rate(hw,pll_10nm->vco_current_rate, 0);
	if (rc) {
"""
new_sr = """	rc = dsi_pll_10nm_vco_set_rate(hw,pll_10nm->vco_current_rate, 0);
	pr_info("DSI_PLL_DBG: set_rate rc=%d DEC=0x%02x FRAC_L=0x%02x OUTDIV=0x%02x\\n",
		rc,
		readl(pll_10nm->phy->pll_base + REG_DSI_10nm_PHY_PLL_DECIMAL_DIV_START_1),
		readl(pll_10nm->phy->pll_base + REG_DSI_10nm_PHY_PLL_FRAC_DIV_START_LOW_1),
		readl(pll_10nm->phy->pll_base + REG_DSI_10nm_PHY_PLL_OUTDIV));
	if (rc) {
"""
assert s.count(old_sr) == 1, "set_rate anchor != 1"
s = s.replace(old_sr, new_sr, 1)

# ---------- 3. start PLL 之后打印（插在 v2 重写块之前）----------
old_start = """	/*
	 * gauguin PLL reset-release rewrite:"""
new_start = """	pr_info("DSI_PLL_DBG: start CMN=0x%08x DEC=0x%02x\\n",
		readl(pll_10nm->phy->base + REG_DSI_10nm_PHY_CMN_CTRL_0),
		readl(pll_10nm->phy->pll_base + REG_DSI_10nm_PHY_PLL_DECIMAL_DIV_START_1));

	/*
	 * gauguin PLL reset-release rewrite:"""
assert s.count(old_start) == 1, "v2 rewrite anchor != 1"
s = s.replace(old_start, new_start, 1)

# ---------- 4. lock_status 整体替换为显式轮询 ----------
start_idx = s.index("static int dsi_pll_10nm_lock_status(struct dsi_pll_10nm *pll)")
end_idx = s.index("\n}\n", start_idx) + len("\n}\n")
new_fn = """static int dsi_pll_10nm_lock_status(struct dsi_pll_10nm *pll)
{
	struct device *dev = &pll->phy->pdev->dev;
	int rc = -ETIMEDOUT;
	u32 status = 0;
	int i;

	for (i = 0; i < 20; i++) {
		status = readl(pll->phy->pll_base +
			       REG_DSI_10nm_PHY_PLL_COMMON_STATUS_ONE);
		pr_info("DSI_PLL_DBG: poll[%d] status=0x%08x DEC=0x%02x FRAC_L=0x%02x CMN=0x%08x\\n",
			i, status,
			readl(pll->phy->pll_base + REG_DSI_10nm_PHY_PLL_DECIMAL_DIV_START_1),
			readl(pll->phy->pll_base + REG_DSI_10nm_PHY_PLL_FRAC_DIV_START_LOW_1),
			readl(pll->phy->base + REG_DSI_10nm_PHY_CMN_CTRL_0));
		if (status & BIT(0)) {
			rc = 0;
			break;
		}
		usleep_range(1000, 2000);
	}

	if (rc)
		DRM_DEV_ERROR(dev, "DSI PLL(%d) lock failed, status=0x%08x\\n",
			      pll->phy->id, status);

	return rc;
}
"""
s = s[:start_idx] + new_fn + s[end_idx:]

p.write_text(s)
print("PATCH v3 APPLIED")
print("enter probe:", s.count(MARK))
print("poll loop:", s.count("DSI_PLL_DBG: poll"))
