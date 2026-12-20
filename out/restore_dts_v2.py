#!/usr/bin/env python3
"""恢复 gauguin DTS 为 apps32 等效（sound v2，无 v3/v4 codec）：从 full-v4 截掉 v3 注释及之后内容。"""
import pathlib, sys

full = pathlib.Path('/home/yao14/gauguin/tmp/gauguin-full-v4.dts')
cur = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts')
bak = pathlib.Path('/home/yao14/gauguin/tmp/gauguin-variant-b.dts')

text = full.read_text()
lines = text.splitlines(keepends=True)
idx = None
for i, l in enumerate(lines):
    if 'gauguin sound codec v3' in l:
        idx = i
        break
if idx is None:
    print('!! v3 marker not found'); sys.exit(1)

out = ''.join(lines[:idx]).rstrip() + '\n'
if not bak.exists():
    bak.write_text(cur.read_text())
    print('saved current (variant B) to', bak)
cur.write_text(out)
print('restored DTS lines:', len(out.splitlines()))
print('has v2 marker:', 'gauguin sound card v2' in out)
print('has v3 marker:', 'gauguin sound codec v3' in out)
print('has vamacro:', 'vamacro' in out)
print('has wcd9370:', 'wcd9370' in out)
