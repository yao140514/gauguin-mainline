#!/usr/bin/env python3
"""DPMS 关屏时保持面板 vddio 供电（幂等，csot / tianma 通用）

用于区分"唤醒失败是重新上电问题还是 DSI 链路问题"：
  1. unprepare 不再 regulator_disable(vddio)，只让面板进入 sleep-in
  2. reset 脉冲结束后读回 GPIO 电平并打印，确认复位线实际状态

用法:
    python3 patch_panel_keep_power.py <panel-*.c>
"""
import pathlib
import re
import sys

MARK = "gauguin panel keep power v1"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "drivers/gpu/drm/panel/panel-tianma-nt36672c.c")
src = path.read_text()

if MARK in src:
    print("%s: already applied" % path.name)
    sys.exit(0)

# 1) unprepare 不关 vddio
old = """\tgpiod_set_value_cansleep(ctx->reset_gpio, 1);
\tregulator_disable(ctx->supply);
"""
new = """\tgpiod_set_value_cansleep(ctx->reset_gpio, 1);
\t/* gauguin panel keep power v1: keep vddio on across DPMS off */
"""
if old not in src:
    sys.exit("!! %s: 找不到 unprepare 的关电代码" % path.name)
src = src.replace(old, new, 1)

# 2) reset 结束后读回 GPIO 电平
m = re.search(r"(\tusleep_range\(120000, 121000\);\n)(})", src)
if not m:
    sys.exit("!! %s: 找不到 reset 脉冲结尾" % path.name)
insert = (m.group(1) +
          "\tdev_info(&ctx->dsi->dev, \"panel reset gpio level=%%d\\n\",\n"
          "\t\t gpiod_get_value_cansleep(ctx->reset_gpio));\n" +
          m.group(2))
src = src[:m.start()] + insert + src[m.end():]

path.write_text(src)
print("%s: keep-power + gpio log applied" % path.name)
