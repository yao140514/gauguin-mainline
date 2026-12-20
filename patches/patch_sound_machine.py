#!/usr/bin/env python3
"""sm8250 机器驱动：注册 xiaomi,gauguin-sndcard（数据 sm7225，同 FP4）（幂等）"""
import pathlib
import sys

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "sound/soc/qcom/sm8250.c")
src = path.read_text()

if "xiaomi,gauguin-sndcard" in src:
    print("gauguin sndcard already registered")
    sys.exit(0)

anchor = '\t{ .compatible = "fairphone,fp4-sndcard", .data = "sm7225" },\n'
if anchor not in src:
    sys.exit("!! 找不到 fp4-sndcard 锚点")
src = src.replace(
    anchor,
    anchor + '\t{ .compatible = "xiaomi,gauguin-sndcard", .data = "sm7225" },\n', 1)
path.write_text(src)
print("gauguin sndcard registered")
