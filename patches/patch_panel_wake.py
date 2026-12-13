#!/usr/bin/env python3
"""面板唤醒诊断与时序加固补丁 v2（幂等，支持 csot / tianma）

在 panel 驱动中加入：
  1. prepare/unprepare 的 dev_info 打印，确认 DPMS 关屏/开屏是否走面板初始化
  2. vddio 上电后的 regulator 状态/电压打印
  3. 初始化重试：读 DCS 0x0a（GET_POWER_MODE），若面板仍处于 sleep-in（0x08）
     或读不到数据，则复位重试，最多 3 次
  4. vddio 上电后等 10ms 再释放复位；sleep-in/out 等待放宽到 120ms

用法:
    python3 patch_panel_wake.py <panel-*.c>
"""
import pathlib
import re
import sys

MARK = "gauguin panel wake debug v2"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "drivers/gpu/drm/panel/panel-csot-nt36672c.c")
src = path.read_text()

if MARK in src:
    print("%s: already applied" % path.name)
    sys.exit(0)

m = re.search(r"static int (nt36672c_\w+)_prepare\(struct drm_panel \*panel\)", src)
if not m:
    sys.exit("!! %s: 找不到 prepare 函数" % path.name)
prefix = m.group(1)
struct = prefix

# 1) 辅助函数：读取并打印 DCS 电源模式
anchor = "static int %s_on(struct %s *ctx)\n{" % (prefix, struct)
helper = """/* gauguin panel wake debug v2: read back DCS power mode so dmesg shows
 * whether the panel really left sleep-in after a modeset.
 */
static void %s_log_power_mode(struct %s *ctx, const char *tag)
{
\tu8 val = 0;
\tint ret;

\tret = mipi_dsi_dcs_read(ctx->dsi, MIPI_DCS_GET_POWER_MODE, &val, 1);
\tdev_info(&ctx->dsi->dev, "panel power mode (%%s): 0x%%02x ret=%%d\\n",
\t\t tag, val, ret);
}

""" % (prefix, struct)
if anchor not in src:
    sys.exit("!! %s: 找不到 on() 定义" % path.name)
src = src.replace(anchor, helper + anchor, 1)

# 2) prepare: vddio 状态打印 + 带读回校验的重试初始化
old = """\t%(p)s_reset(ctx);

\tret = %(p)s_on(ctx);
\tif (ret < 0) {
\t\tdev_err(dev, "Failed to initialize panel: %%d\\n", ret);
\t\tgpiod_set_value_cansleep(ctx->reset_gpio, 1);
\t\tregulator_disable(ctx->supply);
\t\treturn ret;
\t}
""" % {"p": prefix}
new = """\tdev_info(dev, "panel prepare: vddio enabled=%%d voltage=%%d uV\\n",
\t\t regulator_is_enabled(ctx->supply),
\t\t regulator_get_voltage(ctx->supply));

\t/* gauguin panel wake debug v2: retry init while the panel does not answer */
\tfor (int i = 0; i < 3; i++) {
\t\tu8 pm = 0;

\t\tusleep_range(10000, 11000);
\t\tdev_info(dev, "panel prepare: attempt %%d\\n", i + 1);
\t\t%(p)s_reset(ctx);
\t\tret = %(p)s_on(ctx);
\t\tif (ret < 0) {
\t\t\tdev_err(dev, "Failed to initialize panel: %%d\\n", ret);
\t\t\tgpiod_set_value_cansleep(ctx->reset_gpio, 1);
\t\t\tregulator_disable(ctx->supply);
\t\t\treturn ret;
\t\t}
\t\tif (mipi_dsi_dcs_read(ctx->dsi, MIPI_DCS_GET_POWER_MODE, &pm, 1) > 0 &&
\t\t    pm != 0x08)
\t\t\tbreak;
\t\tdev_warn(dev, "panel still asleep (pm=0x%%02x), retry\\n", pm);
\t}
\t%(p)s_log_power_mode(ctx, "after-init");
""" % {"p": prefix}
if old not in src:
    sys.exit("!! %s: 找不到 prepare 的 reset/on 块" % path.name)
src = src.replace(old, new, 1)

# 3) prepare 结束前再读一次
old = "\tmsleep(28); /* TODO: Is this panel-dependent? */\n\n\treturn 0;\n}"
new = ("\tmsleep(28); /* TODO: Is this panel-dependent? */\n\n"
       "\t%s_log_power_mode(ctx, \"after-pps\");\n"
       "\treturn 0;\n}") % prefix
if old not in src:
    sys.exit("!! %s: 找不到 prepare 尾部 msleep(28)" % path.name)
src = src.replace(old, new, 1)

# 4) unprepare 日志
old = ("\tret = %s_off(ctx);\n"
       "\tif (ret < 0)\n"
       "\t\tdev_err(dev, \"Failed to un-initialize panel: %%d\\n\", ret);") % prefix
new = ("\tdev_info(dev, \"panel unprepare: enter\\n\");\n"
       "\tret = %s_off(ctx);\n"
       "\tif (ret < 0)\n"
       "\t\tdev_err(dev, \"Failed to un-initialize panel: %%d\\n\", ret);\n"
       "\t%s_log_power_mode(ctx, \"after-off\");") % (prefix, prefix)
if old not in src:
    sys.exit("!! %s: 找不到 unprepare 的 off 块" % path.name)
src = src.replace(old, new, 1)

# 5) sleep-in / sleep-out 等待放宽
count = 0
for val in ("70", "60"):
    pat = "mipi_dsi_msleep(&dsi_ctx, %s);" % val
    count += src.count(pat)
    src = src.replace(pat, "mipi_dsi_msleep(&dsi_ctx, 120);")
if count == 0:
    sys.exit("!! %s: 没有找到可放宽的 msleep(70/60)" % path.name)

path.write_text(src)
print("%s: panel wake patch v2 applied (%s, %d delays widened)" % (path.name, prefix, count))
