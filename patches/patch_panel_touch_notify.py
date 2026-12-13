#!/usr/bin/env python3
"""面板驱动向触摸驱动通知显示开关（幂等，csot / tianma 通用）

在 prepare 成功（显示初始化完成）与 unprepare（display off）后调用
novatek_nt36672c_display_event()，让触摸驱动在唤醒后重新上传固件。

触摸驱动未编入时通过 weak 符号自动跳过。

用法:
    python3 patch_panel_touch_notify.py <panel-*.c>
"""
import pathlib
import re
import sys

MARK = "gauguin panel touch notify v1"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "drivers/gpu/drm/panel/panel-tianma-nt36672c.c")
src = path.read_text()

if MARK in src:
    print("%s: already applied" % path.name)
    sys.exit(0)

# 1) weak 声明
m = re.search(r"struct nt36672c_(csot|tianma) \{", src)
if not m:
    sys.exit("!! %s: 找不到面板结构体" % path.name)
prefix = "nt36672c_" + m.group(1)
old = m.group(0)
new = ("/* " + MARK + " */\n"
       "extern void novatek_nt36672c_display_event(bool on) __weak;\n\n"
       + old)
src = src.replace(old, new, 1)

# 2) prepare 成功后通知显示已开
old = "\t%s_log_power_mode(ctx, \"after-pps\");\n\treturn 0;" % prefix
new = ("\t%s_log_power_mode(ctx, \"after-pps\");\n"
       "\tif (novatek_nt36672c_display_event)\n"
       "\t\tnovatek_nt36672c_display_event(true);\n"
       "\treturn 0;") % prefix
if old not in src:
    sys.exit("!! %s: 找不到 prepare 尾部" % path.name)
src = src.replace(old, new, 1)

# 3) unprepare 末尾通知显示已关
old = """\t/* gauguin panel keep vddio v1: keep vddio on, touch shares this rail */

\treturn 0;
}"""
new = """\t/* gauguin panel keep vddio v1: keep vddio on, touch shares this rail */

\t/* %s */
\tif (novatek_nt36672c_display_event)
\t\tnovatek_nt36672c_display_event(false);

\treturn 0;
}""" % MARK
if old not in src:
    sys.exit("!! %s: 找不到 unprepare 尾部" % path.name)
src = src.replace(old, new, 1)

path.write_text(src)
print("%s: touch notify patch applied" % path.name)
