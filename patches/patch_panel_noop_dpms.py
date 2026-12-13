#!/usr/bin/env python3
"""DPMS 全空操作：面板初始化后不再发送任何 DCS 命令（幂等，csot / tianma）

现象：该面板在 video 会话结束后无法再接受 DCS 命令（0x28/0x29 也会失败），
导致唤醒后永远是"只亮背光"。改为：
  - unprepare: 直接返回，不发 0x28、不复位、不断电
  - prepare:   首次完整初始化；之后直接返回
息屏/唤醒完全依赖 CRTC 关开与视频流恢复，屏幕则由背光控制。

用法（在 keepalive 补丁之后应用）:
    python3 patch_panel_noop_dpms.py <panel-*.c>
"""
import pathlib
import sys

MARK = "gauguin panel noop dpms v1"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "drivers/gpu/drm/panel/panel-tianma-nt36672c.c")
src = path.read_text()

if MARK in src:
    print("%s: already applied" % path.name)
    sys.exit(0)

# 1) prepare: 已初始化直接返回
old = """\t/* gauguin panel keepalive v1 */
\tif (ctx->initialized) {
\t\tdev_info(dev, "panel prepare: keepalive, display on only\\n");
\t\tmipi_dsi_dcs_set_display_on(ctx->dsi);
\t\tmsleep(20);
\t\treturn 0;
\t}"""
new = """\t/* gauguin panel noop dpms v1 */
\tif (ctx->initialized) {
\t\tdev_info(dev, "panel prepare: noop, panel kept initialized\\n");
\t\treturn 0;
\t}"""
if old not in src:
    sys.exit("!! %s: 找不到 prepare 的 keepalive 块" % path.name)
src = src.replace(old, new, 1)

# 2) unprepare: 完全空操作（同时删掉不再使用的 ret 声明）
old = """\tstruct device *dev = &ctx->dsi->dev;
\tint ret;

\tdev_info(dev, "panel unprepare: enter\\n");
\t/* gauguin panel keepalive v1: keep panel initialized, display off only */
\tdev_info(dev, "panel unprepare: keepalive, display off only\\n");
\tmipi_dsi_dcs_set_display_off(ctx->dsi);
\tmsleep(20);

\treturn 0;
}"""
new = """\tstruct device *dev = &ctx->dsi->dev;

\t/* gauguin panel noop dpms v1: keep panel initialized and display on */
\tdev_info(dev, "panel unprepare: noop, panel kept initialized\\n");
\treturn 0;
}"""
if old not in src:
    sys.exit("!! %s: 找不到 unprepare 的 keepalive 块" % path.name)
src = src.replace(old, new, 1)

path.write_text(src)
print("%s: noop dpms patch applied" % path.name)
