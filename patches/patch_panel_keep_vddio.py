#!/usr/bin/env python3
"""DPMS 关屏时保持面板 vddio 供电（避免连带切断触摸控制器）

现象：DSI 保活后唤醒画面正常，但触摸失效；触摸节点没有独立 supply，
      与面板共用 vreg_l1e，面板 unprepare 时 regulator_disable 会把
      触摸控制器一起断电，而触摸驱动不会重新 probe。

改为：unprepare 只让面板 sleep-in（0x28/0x10）+ 复位，不再关闭 vddio。

用法:
    python3 patch_panel_keep_vddio.py <panel-*.c>
"""
import pathlib
import sys

MARK = "gauguin panel keep vddio v1"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "drivers/gpu/drm/panel/panel-tianma-nt36672c.c")
src = path.read_text()

if MARK in src:
    print("%s: already applied" % path.name)
    sys.exit(0)

old = "\tgpiod_set_value_cansleep(ctx->reset_gpio, 1);\n\tregulator_disable(ctx->supply);\n"
new = ("\tgpiod_set_value_cansleep(ctx->reset_gpio, 1);\n"
       "\t/* " + MARK + ": keep vddio on, touch shares this rail */\n")
if old not in src:
    sys.exit("!! %s: 找不到 unprepare 的关电代码" % path.name)
src = src.replace(old, new, 1)

path.write_text(src)
print("%s: keep-vddio patch applied" % path.name)
