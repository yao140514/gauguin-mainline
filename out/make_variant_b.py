#!/usr/bin/env python3
"""从完整 v4 DTS 生成变体 B："macros + swr controllers only"（无 wcd937x codec、无 WCD 链路）"""
import pathlib
import re
import sys

full = pathlib.Path('/home/yao14/gauguin/tmp/gauguin-full-v4.dts')
dst = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts')
text = full.read_text()


def find_block(text, pattern):
    m = re.search(pattern, text)
    if not m:
        print('!! not found:', pattern)
        return None
    i = text.index('{', m.start())
    depth = 0
    j = i
    while j < len(text):
        if text[j] == '{':
            depth += 1
        elif text[j] == '}':
            depth -= 1
            if depth == 0:
                k = j + 1
                while k < len(text) and text[k] in ' \t\n':
                    k += 1
                if k < len(text) and text[k] == ';':
                    k += 1
                return (m.start(), k)
        j += 1
    return None


def cut(text, pattern):
    r = find_block(text, pattern)
    if not r:
        return text
    return text[:r[0]] + text[r[1]:]


# 删 wcd9370 节点（及 v4 的 &wcd9370 阈值覆盖）
text = cut(text, r'\n\s*wcd9370: audio-codec-0\s*\{')
text = cut(text, r'\n&wcd9370\s*\{')
# 删 sound 卡里的 WCD 两个 DAI link
text = cut(text, r'\n\s*wcd-playback-dai-link\s*\{')
text = cut(text, r'\n\s*wcd-capture-dai-link\s*\{')
# 删 swr 下的 sdw codec 子节点
text = cut(text, r'\n\s*wcd937x_rx: codec@0,4\s*\{')
text = cut(text, r'\n\s*wcd937x_tx: codec@0,3\s*\{')

dst.write_text(text)
print('variant B written ->', dst, len(text))
