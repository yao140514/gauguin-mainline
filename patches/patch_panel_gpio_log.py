#!/usr/bin/env python3
"""复位 GPIO 电平读回日志（幂等，csot / tianma 通用）

在 reset 脉冲（释放后 120ms）结束时打印 GPIO 实际电平，
确认 ACTIVE_LOW 复位线确实被驱动到释放状态。

用法:
    python3 patch_panel_gpio_log.py <panel-*.c>
"""
import pathlib
import sys

MARK = "gauguin panel reset gpio log v1"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "drivers/gpu/drm/panel/panel-tianma-nt36672c.c")
src = path.read_text()

if MARK in src:
    print("%s: already applied" % path.name)
    sys.exit(0)

old = """\tgpiod_set_value_cansleep(ctx->reset_gpio, 0);
\tusleep_range(120000, 121000);
}"""
new = """\tgpiod_set_value_cansleep(ctx->reset_gpio, 0);
\tusleep_range(120000, 121000);
\t/* gauguin panel reset gpio log v1 */
\tdev_info(&ctx->dsi->dev, "panel reset gpio level=%d\\n",
\t\t gpiod_get_value_cansleep(ctx->reset_gpio));
}"""
if old not in src:
    sys.exit("!! %s: 找不到 reset 脉冲结尾" % path.name)
src = src.replace(old, new, 1)

path.write_text(src)
print("%s: reset gpio log applied" % path.name)
