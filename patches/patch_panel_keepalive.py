#!/usr/bin/env python3
"""面板保活（keepalive）补丁：DPMS 关屏不再 sleep-in / 复位 / 断电

背景：该面板在 DPMS 关屏后重新初始化始终失败（供电、复位、PLL、时序均正常，
但 DCS 无响应），而冷启动（bootloader 初始化）正常。为恢复可用性，改为
"面板保持初始化状态，只关显示"：

  - unprepare: 只发 0x28 (display off)，不发 0x10、不复位、不断电
  - prepare:   首次走完整初始化；之后只发 0x29 (display on)

注意：这是可用性 workaround，功耗略高；等根因查清后再换回标准流程。

用法（在 wake/reset/sleepout/gpio 补丁之后应用）:
    python3 patch_panel_keepalive.py <panel-*.c>
"""
import pathlib
import re
import sys

MARK = "gauguin panel keepalive v1"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "drivers/gpu/drm/panel/panel-tianma-nt36672c.c")
src = path.read_text()

if MARK in src:
    print("%s: already applied" % path.name)
    sys.exit(0)

m = re.search(r"struct nt36672c_(csot|tianma) \{", src)
if not m:
    sys.exit("!! %s: 找不到 panel 结构体" % path.name)
family = m.group(1)
prefix = "nt36672c_" + family

# 1) 结构体加 initialized 标记
old = "\tstruct gpio_desc *reset_gpio;\n};"
new = "\tstruct gpio_desc *reset_gpio;\n\t/* %s */\n\tbool initialized;\n};" % MARK
if old not in src:
    sys.exit("!! %s: 找不到结构体尾部" % path.name)
src = src.replace(old, new, 1)

# 2) prepare: 已初始化则只开显示
old = """\tstruct drm_dsc_picture_parameter_set pps;
\tint ret;

\tret = regulator_enable(ctx->supply);"""
new = """\tstruct drm_dsc_picture_parameter_set pps;
\tint ret;

\t/* %(mk)s */
\tif (ctx->initialized) {
\t\tdev_info(dev, "panel prepare: keepalive, display on only\\n");
\t\tmipi_dsi_dcs_set_display_on(ctx->dsi);
\t\tmsleep(20);
\t\treturn 0;
\t}

\tret = regulator_enable(ctx->supply);""" % {"mk": MARK}
if old not in src:
    sys.exit("!! %s: 找不到 prepare 入口" % path.name)
src = src.replace(old, new, 1)

# 3) 首次初始化成功后置位
old = "\t%s_log_power_mode(ctx, \"after-pps\");\n\treturn 0;" % prefix
new = ("\tctx->initialized = true; /* %s */\n"
       "\t%s_log_power_mode(ctx, \"after-pps\");\n"
       "\treturn 0;") % (MARK, prefix)
if old not in src:
    sys.exit("!! %s: 找不到 prepare 成功返回处" % path.name)
src = src.replace(old, new, 1)

# 4) unprepare: 只关显示，保持面板初始化
old = """\tret = %(p)s_off(ctx);
\tif (ret < 0)
\t\tdev_err(dev, "Failed to un-initialize panel: %%d\\n", ret);
\t%(p)s_log_power_mode(ctx, "after-off");

\tgpiod_set_value_cansleep(ctx->reset_gpio, 1);
\tregulator_disable(ctx->supply);

\treturn 0;
}""" % {"p": prefix}
new = """\t/* %(mk)s: keep panel initialized, display off only */
\tdev_info(dev, "panel unprepare: keepalive, display off only\\n");
\tmipi_dsi_dcs_set_display_off(ctx->dsi);
\tmsleep(20);

\treturn 0;
}""" % {"mk": MARK}
if old not in src:
    sys.exit("!! %s: 找不到 unprepare 主体" % path.name)
src = src.replace(old, new, 1)

path.write_text(src)
print("%s: keepalive patch applied (%s)" % (path.name, prefix))
