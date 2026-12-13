#!/usr/bin/env python3
"""面板初始化前先退出 sleep-in（幂等，csot / tianma 通用）

生成自 vendor DTS 的初始化序列把 0x11（exit sleep）放在末尾，这依赖
bootloader 已经点亮过面板。冷启动/DPMS 重新上电后，面板处于 sleep-in，
会忽略 0x11 之前的页切换/配置命令，导致初始化全部丢失。

补丁在每次 reset 之后、初始化序列之前发送 exit_sleep_mode + 120ms。

用法:
    python3 patch_panel_sleepout.py <panel-*.c>
"""
import pathlib
import re
import sys

MARK = "gauguin panel sleep-out first v1"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "drivers/gpu/drm/panel/panel-tianma-nt36672c.c")
src = path.read_text()

if MARK in src:
    print("%s: already applied" % path.name)
    sys.exit(0)

pat = re.compile(
    r'(\t\t(\w+)_reset\(ctx\);\n)'
    r'(\t\tret = \2_on\(ctx\);)')
m = pat.search(src)
if not m:
    sys.exit("!! %s: 找不到 reset/on 调用" % path.name)

insert = (m.group(1) +
          "\t\t/* gauguin panel sleep-out first v1: wake panel before init */\n"
          "\t\tmipi_dsi_dcs_exit_sleep_mode(ctx->dsi);\n"
          "\t\tmsleep(120);\n" +
          m.group(3))
src = src[:m.start()] + insert + src[m.end():]

path.write_text(src)
print("%s: sleep-out-first patch applied" % path.name)
