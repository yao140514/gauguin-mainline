#!/usr/bin/env python3
"""面板复位时序加固（幂等，csot / tianma 通用）

1. 复位脉冲：保持断言 10ms、释放后等待 120ms（原 1ms / 10ms 偏短）
2. 初始化重试时先给 vddio 做一次完整断电再上电（模拟冷启动，
   用于排查"重新上电后面板不响应"的闩锁问题）

用法:
    python3 patch_panel_reset.py <panel-*.c>
"""
import pathlib
import re
import sys

MARK = "gauguin panel reset timing v1"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "drivers/gpu/drm/panel/panel-tianma-nt36672c.c")
src = path.read_text()

if MARK in src:
    print("%s: already applied" % path.name)
    sys.exit(0)

# 1) 复位脉冲时序
old = """\tgpiod_set_value_cansleep(ctx->reset_gpio, 1);
\tusleep_range(1000, 2000);
\tgpiod_set_value_cansleep(ctx->reset_gpio, 0);
\tusleep_range(10000, 11000);"""
new = """\t/* gauguin panel reset timing v1: 10ms assert, 120ms post-release */
\tgpiod_set_value_cansleep(ctx->reset_gpio, 1);
\tusleep_range(10000, 11000);
\tgpiod_set_value_cansleep(ctx->reset_gpio, 0);
\tusleep_range(120000, 121000);"""
if old not in src:
    sys.exit("!! %s: 找不到 reset 脉冲时序" % path.name)
src = src.replace(old, new, 1)

# 2) 重试前做一次 vddio 断电重启
pat = re.compile(
    r'(\t\tdev_info\(dev, "panel prepare: attempt %d\\n", i \+ 1\);\n)'
    r'(\t\t(\w+)_reset\(ctx\);)')
m = pat.search(src)
if not m:
    sys.exit("!! %s: 找不到重试循环" % path.name)
power_cycle = ("\t\t/* gauguin panel reset timing v1: cold power cycle before retry */\n"
               "\t\tif (i > 0) {\n"
               "\t\t\tregulator_disable(ctx->supply);\n"
               "\t\t\tmsleep(50);\n"
               "\t\t\tregulator_enable(ctx->supply);\n"
               "\t\t\tusleep_range(20000, 21000);\n"
               "\t\t}\n")
src = src[:m.start(2)] + power_cycle + src[m.start(2):]

path.write_text(src)
print("%s: reset timing patch applied" % path.name)
