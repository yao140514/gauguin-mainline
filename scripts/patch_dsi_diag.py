import pathlib

p = pathlib.Path("/home/yao14/gauguin/linux-7.3.7/drivers/gpu/drm/msm/dsi/phy/dsi_phy_10nm.c")
s = p.read_text()

diag = (
    "\tpr_info(\"DSI_PHY_DIAG: base=%px pll=%px\\n\",\n"
    "\t\tpll_10nm->phy->base, pll_10nm->phy->pll_base);\n"
    "\tpr_info(\"DSI_PHY_DIAG: CMN_CTRL_0=0x%08x PLL_STATUS=0x%08x DEC=0x%08x SYSMUX=0x%08x\\n\",\n"
    "\t\treadl(pll_10nm->phy->base + REG_DSI_10nm_PHY_CMN_CTRL_0),\n"
    "\t\treadl(pll_10nm->phy->pll_base + REG_DSI_10nm_PHY_PLL_COMMON_STATUS_ONE),\n"
    "\t\treadl(pll_10nm->phy->pll_base + REG_DSI_10nm_PHY_PLL_DECIMAL_DIV_START_1),\n"
    "\t\treadl(pll_10nm->phy->pll_base + REG_DSI_10nm_PHY_PLL_SYSTEM_MUXES));\n"
    "\t{\n"
    "\t\tu32 orig = readl(pll_10nm->phy->pll_base + REG_DSI_10nm_PHY_PLL_SYSTEM_MUXES);\n"
    "\t\twritel(0x5a5a5a5a, pll_10nm->phy->pll_base + REG_DSI_10nm_PHY_PLL_SYSTEM_MUXES);\n"
    "\t\tpr_info(\"DSI_PHY_DIAG: write-test readback=0x%08x (wrote 0x5a5a5a5a)\\n\",\n"
    "\t\t\treadl(pll_10nm->phy->pll_base + REG_DSI_10nm_PHY_PLL_SYSTEM_MUXES));\n"
    "\t\twritel(orig, pll_10nm->phy->pll_base + REG_DSI_10nm_PHY_PLL_SYSTEM_MUXES);\n"
    "\t}\n"
)

anchor = "\tdsi_pll_enable_pll_bias(pll_10nm);\n"
idx = s.index(anchor)
s = s[:idx] + diag + s[idx:]
p.write_text(s)
print("PATCHED, diag count =", s.count("DSI_PHY_DIAG"))
