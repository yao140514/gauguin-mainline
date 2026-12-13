# gauguin/SM7225 (lagoon) DSI PLL 修复补丁
# 依据：ACK 4.19 techpack/display/pll/dsi_pll_10nm.c 与 mainline 的序列对比
# 1) 移植下游 dsi_pll_init_val()（41 个 PLL 模拟寄存器默认值，mainline 完全缺失）
# 2) CMN_CLK_CFG0 bit/pix div 读回 0 时防护（gauguin ABL 清了 PHY CMN 域，
#    上游隐含依赖 bootloader 留下有效 CFG0；除零即由此而来）
# 3) recalc_rate 零值回退到 min_pll_rate（防护 probe 期时钟链）
import pathlib
import sys

# 用法: patch_lagoon_pll.py [dsi_phy_10nm.c 的路径]
# 默认当前工作目录的相对路径（build-gauguin.sh 在内核源码根目录下调用）
target = sys.argv[1] if len(sys.argv) > 1 else "drivers/gpu/drm/msm/dsi/phy/dsi_phy_10nm.c"
p = pathlib.Path(target)
s = p.read_text()

# ---------- 1. lagoon init_val 函数 ----------
init_fn = r'''
/*
 * Default analog values for the lagoon (SM6350/SM7225) 10nm DSI PLL.
 * Ported from the downstream techpack driver (dsi_pll_init_val in
 * techpack/display/pll/dsi_pll_10nm.c): the mainline hzindep/commit
 * sequences only cover a subset of the analog registers, and the
 * band-select calibration block is never programmed, so the PLL
 * never locks without these defaults.  Register offsets that are not
 * in the generated dsi_phy_10nm.xml.h are written literally.
 */
static void dsi_pll_lagoon_init_val(struct dsi_pll_10nm *pll)
{
	void __iomem *base = pll->phy->pll_base;

	writel(0x3f, base + 0x008);	/* PLL_INT_LOOP_SETTINGS */
	writel(0x00, base + 0x00c);	/* PLL_INT_LOOP_SETTINGS_TWO */
	writel(0x00, base + 0x014);	/* PLL_ANALOG_CONTROLS_FOUR */
	writel(0x80, base + 0x018);	/* PLL_INT_LOOP_CONTROLS */
	writel(0x00, base + 0x028);	/* PLL_FREQ_UPDATE_CONTROL_OVERRIDES */
	writel(0x00, base + 0x034);	/* PLL_BAND_SEL_CAL_TIMER_LOW */
	writel(0x02, base + 0x038);	/* PLL_BAND_SEL_CAL_TIMER_HIGH */
	writel(0x82, base + 0x03c);	/* PLL_BAND_SEL_CAL_SETTINGS */
	writel(0x00, base + 0x040);	/* PLL_BAND_SEL_MIN */
	writel(0xff, base + 0x044);	/* PLL_BAND_SEL_MAX */
	writel(0x00, base + 0x048);	/* PLL_BAND_SEL_PFILT */
	writel(0x00, base + 0x04c);	/* PLL_BAND_SEL_IFILT */
	writel(0x25, base + 0x050);	/* PLL_BAND_SEL_CAL_SETTINGS_TWO */
	writel(0x4f, base + 0x058);	/* PLL_BAND_SEL_CAL_SETTINGS_FOUR */
	writel(0x0a, base + 0x05c);	/* PLL_BAND_SEL_ICODE_HIGH */
	writel(0x00, base + 0x060);	/* PLL_BAND_SEL_ICODE_LOW */
	writel(0x42, base + 0x084);	/* PLL_GAIN */
	writel(0x00, base + 0x088);	/* PLL_ICODE_LOW */
	writel(0x00, base + 0x08c);	/* PLL_ICODE_HIGH */
	writel(0x30, base + 0x090);	/* PLL_LOCKDET */
	writel(0x04, base + 0x098);	/* PLL_FASTLOCK_CONTROL */
	writel(0x00, base + 0x09c);	/* PLL_PASS_OUT_OVERRIDE_ONE */
	writel(0x00, base + 0x0a0);	/* PLL_PASS_OUT_OVERRIDE_TWO */
	writel(0x01, base + 0x0ac);	/* PLL_RATE_CHANGE */
	writel(0x08, base + 0x0b0);	/* PLL_PLL_DIGITAL_TIMERS */
	writel(0x00, base + 0x0c8);	/* PLL_DEC_FRAC_MUXES */
	writel(0x03, base + 0x0ec);	/* PLL_MASH_CONTROL */
	writel(0x00, base + 0x108);	/* PLL_SSC_MUX_CONTROL */
	writel(0x00, base + REG_DSI_10nm_PHY_PLL_SSC_CONTROL);
	writel(0x03, base + 0x16c);	/* PLL_FASTLOCK_EN_BAND */
	writel(0x00, base + 0x17c);	/* PLL_FREQ_TUNE_ACCUM_INIT_MUX */
	writel(0x19, base + 0x188);	/* PLL_PLL_LOCK_MIN_DELAY */
	writel(0x00, base + 0x190);	/* PLL_SPARE_AND_JPC_OVERRIDES */
	writel(0x40, base + 0x194);	/* PLL_BIAS_CONTROL_1 */
	writel(0x20, base + 0x198);	/* PLL_BIAS_CONTROL_2 */
	writel(0x00, base + 0x19c);	/* PLL_ALOG_OBSV_BUS_CTRL_1 */
	writel(0x10, base + REG_DSI_10nm_PHY_PLL_CORE_INPUT_OVERRIDE);
}

'''

anchor_fn = "static void dsi_pll_config_hzindep_reg(struct dsi_pll_10nm *pll)\n{"
assert anchor_fn in s, "hzindep anchor missing"
s = s.replace(anchor_fn, init_fn.lstrip("\n") + anchor_fn, 1)

# ---------- 2. vco_set_rate 里调用（与下游位置一致：setup_config 之前）----------
anchor_call = "\tpll_10nm->vco_current_rate = rate;\n\n\tdsi_pll_setup_config(&config);"
assert anchor_call in s, "vco_set_rate anchor missing"
s = s.replace(
    anchor_call,
    "\tpll_10nm->vco_current_rate = rate;\n\n"
    "\tdsi_pll_lagoon_init_val(pll_10nm);\n\n"
    "\tdsi_pll_setup_config(&config);",
    1,
)

# ---------- 3. save_state：CFG0 div=0 防护 ----------
old_save = '''	cmn_clk_cfg0 = readl(phy_base + REG_DSI_10nm_PHY_CMN_CLK_CFG0);
	cached->bit_clk_div = cmn_clk_cfg0 & 0xf;
	cached->pix_clk_div = (cmn_clk_cfg0 & 0xf0) >> 4;'''
new_save = '''	cmn_clk_cfg0 = readl(phy_base + REG_DSI_10nm_PHY_CMN_CLK_CFG0);
	cached->bit_clk_div = cmn_clk_cfg0 & 0xf;
	cached->pix_clk_div = (cmn_clk_cfg0 & 0xf0) >> 4;

	/*
	 * Some bootloaders (e.g. gauguin ABL) clear the PHY common block
	 * before jumping to the kernel, leaving CLK_CFG0 at zero.  The
	 * upstream code implicitly assumes the bootloader left a valid
	 * divider behind; restore a sane byte/bit divider (8 => byte clk =
	 * bit clk / 8) so rate recalculation does not divide by zero.
	 */
	if (!cached->bit_clk_div)
		cached->bit_clk_div = 8;
	if (!cached->pix_clk_div)
		cached->pix_clk_div = 8;'''
assert old_save in s, "save_state anchor missing"
s = s.replace(old_save, new_save, 1)

# ---------- 4. recalc_rate：零值回退为非零（vco_current_rate 或 min_pll_rate）----------
old_recalc = '''	vco_rate = pll_freq;
	pll_10nm->vco_current_rate = vco_rate;
'''
new_recalc = '''	vco_rate = pll_freq;

	if (!vco_rate) {
		/*
		 * The PLL analog domain may not be powered yet (e.g. during
		 * early clock registration), in which case the registers read
		 * back as zero.  Return a sane non-zero rate so downstream
		 * dividers do not hit a divide-by-zero during early rate
		 * propagation.
		 */
		if (pll_10nm->vco_current_rate)
			return (unsigned long)pll_10nm->vco_current_rate;
		return pll_10nm->phy->cfg->min_pll_rate;
	}

	pll_10nm->vco_current_rate = vco_rate;
'''
assert s.count(old_recalc) == 1, "recalc anchor count != 1"
s = s.replace(old_recalc, new_recalc, 1)

p.write_text(s)
print("PATCH APPLIED")
print("init_val fn:", s.count("dsi_pll_lagoon_init_val"))
print("CFG0 guard:", s.count("cached->bit_clk_div = 8"))
print("recalc fallback:", s.count("min_pll_rate;"))
