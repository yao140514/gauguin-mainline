import io, sys

p = '/home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c'
s = io.open(p, encoding='utf-8').read()

# 1) 增加 SSP_PERIOD 位域与帧同步常量
old1 = """#define SWRM_MCP_FRAME_CTRL_BANK_ROW_CTRL_BMSK			GENMASK(7, 3)"""
new1 = """#define SWRM_MCP_FRAME_CTRL_BANK_ROW_CTRL_BMSK			GENMASK(7, 3)
#define SWRM_MCP_FRAME_CTRL_BANK_SSP_PERIOD_BMSK		GENMASK(23, 16)
#define SWRM_MCP_FRAME_CTRL_BANK_SSP_PERIOD_SHFT		16
#define SWRM_FRAME_SYNC_SEL					4000"""

if old1 not in s:
    print('P1_NOT_FOUND')
    sys.exit(1)
s = s.replace(old1, new1, 1)

# 2) 增加 ssp_period 计算 helper（放在 qcom_swrm_init 之前）
old2 = """static int qcom_swrm_init(struct qcom_swrm_ctrl *ctrl)
{
	u32 val;

	/* Clear Rows and Cols */
	val = FIELD_PREP(SWRM_MCP_FRAME_CTRL_BANK_ROW_CTRL_BMSK, ctrl->rows_index);
	val |= FIELD_PREP(SWRM_MCP_FRAME_CTRL_BANK_COL_CTRL_BMSK, ctrl->cols_index);
"""

new2 = """/*
 * 按 vendor 的 swrm_get_ssp_period() 计算 SSP 周期：
 *   ssp_period = (bus_clk * 2) / (rows * cols * frame_sync)
 * mainline 原先把这个字段留 0（等价 period=1），SM7225 上会导致
 * 数据帧采样周期错误——命令通道正常但音频数据完全丢失。
 */
static u32 qcom_swrm_ssp_period(struct sdw_bus *bus)
{
	u32 rows = bus->params.row ? bus->params.row : 50;
	u32 cols = bus->params.col ? bus->params.col : 16;
	u32 period;

	period = (DEFAULT_CLK_FREQ * 2) / (rows * cols * SWRM_FRAME_SYNC_SEL);

	return period ? period : 1;
}

static int qcom_swrm_init(struct qcom_swrm_ctrl *ctrl)
{
	u32 val;

	/* Clear Rows and Cols */
	val = FIELD_PREP(SWRM_MCP_FRAME_CTRL_BANK_ROW_CTRL_BMSK, ctrl->rows_index);
	val |= FIELD_PREP(SWRM_MCP_FRAME_CTRL_BANK_COL_CTRL_BMSK, ctrl->cols_index);
	val |= FIELD_PREP(SWRM_MCP_FRAME_CTRL_BANK_SSP_PERIOD_BMSK,
			  qcom_swrm_ssp_period(&ctrl->bus) - 1);

	dev_info(ctrl->dev, "SWR-FRAME init row=%u col=%u ssp=%u val=0x%x\\n",
		 ctrl->bus.params.row, ctrl->bus.params.col,
		 qcom_swrm_ssp_period(&ctrl->bus), val);
"""

if old2 not in s:
    print('P2_NOT_FOUND')
    sys.exit(1)
s = s.replace(old2, new2, 1)

# 3) pre_bank_switch 每次切 bank 时补齐 SSP_PERIOD
old3 = """	u32p_replace_bits(&val, ctrl->cols_index, SWRM_MCP_FRAME_CTRL_BANK_COL_CTRL_BMSK);
	u32p_replace_bits(&val, ctrl->rows_index, SWRM_MCP_FRAME_CTRL_BANK_ROW_CTRL_BMSK);

	return ctrl->reg_write(ctrl, reg, val);"""

new3 = """	u32p_replace_bits(&val, ctrl->cols_index, SWRM_MCP_FRAME_CTRL_BANK_COL_CTRL_BMSK);
	u32p_replace_bits(&val, ctrl->rows_index, SWRM_MCP_FRAME_CTRL_BANK_ROW_CTRL_BMSK);
	u32p_replace_bits(&val, qcom_swrm_ssp_period(bus) - 1,
			  SWRM_MCP_FRAME_CTRL_BANK_SSP_PERIOD_BMSK);

	return ctrl->reg_write(ctrl, reg, val);"""

if old3 not in s:
    print('P3_NOT_FOUND')
    sys.exit(1)
s = s.replace(old3, new3, 1)

io.open(p, 'w', encoding='utf-8').write(s)
print('PATCHED_OK')
