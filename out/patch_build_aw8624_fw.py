#!/usr/bin/env python3
"""build-gauguin.sh: 把 AW8624 固件加入 initramfs（幂等）"""
import pathlib

p = pathlib.Path("/home/yao14/gauguin/scripts/build-gauguin.sh")
s = p.read_text()

anchor = 'mkdir -p "$OUT"\n(cd "$IR" && find . -print0'
block = """# AW8624 触觉 RAM 固件（驱动内建，probe 早于 rootfs 挂载）
if [ -f "$PATCH/firmware/aw8624_haptic.bin" ]; then
    cp "$PATCH/firmware/aw8624_haptic.bin" "$IR/lib/firmware/"
    if [ -f "$PATCH/firmware/aw8624_rtp.bin" ]; then
        cp "$PATCH/firmware/aw8624_rtp.bin" "$IR/lib/firmware/"
    fi
    log "AW8624 固件已打包"
fi
"""

if "AW8624 固件已打包" not in s:
    assert anchor in s, "找不到 initramfs 打包锚点"
    s = s.replace(anchor, block + anchor, 1)

p.write_text(s)
print("build-gauguin.sh: AW8624 固件打包已插入")
