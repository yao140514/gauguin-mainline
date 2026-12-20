#!/usr/bin/env python3
"""从完整 DTS 生成二分变体：删掉指定命名的节点块（按花括号配对）。"""
import pathlib
import re
import sys

src_path = pathlib.Path(sys.argv[1])
out_path = pathlib.Path(sys.argv[2])
mode = sys.argv[3]  # "macros_only" | "no_wcd_links" ...

text = src_path.read_text()


def find_block(text, pattern):
    """返回 (start, end) 覆盖 pattern 开始的整个 { ... }; 块"""
    m = re.search(pattern, text)
    if not m:
        return None
    i = text.index('{', m.start())
    depth = 0
    j = i
    while j < len(text):
        c = text[j]
        if c == '{':
            depth += 1
        elif c == '}':
            depth -= 1
            if depth == 0:
                # 吃掉后面的 ;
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
        print('!! not found:', pattern)
        return text
    return text[:r[0]] + text[r[1]:]


if mode == 'macros_only':
    # 去掉 swr1/swr2 控制器（连带 sdw codec 子节点）、wcd9370、WCD 两个 DAI link
    text = cut(text, r'\bswr1: soundwire@3210000\s*\{')
    text = cut(text, r'\bswr2: soundwire@3230000\s*\{')
    text = cut(text, r'\bwcd9370: audio-codec-0\s*\{')
    text = cut(text, r'\bwcd-playback-dai-link\s*\{')
    text = cut(text, r'\bwcd-capture-dai-link\s*\{')
elif mode == 'no_wcd_links':
    # 保留 swr+wcd 节点，只删 sound 卡里的两个 WCD DAI link
    text = cut(text, r'\bwcd-playback-dai-link\s*\{')
    text = cut(text, r'\bwcd-capture-dai-link\s*\{')
elif mode == 'no_swr_wcd':
    # 保留宏，仅删 swr（含其子节点）但保留 wcd9370 节点（会 deferred）
    text = cut(text, r'\bswr1: soundwire@3210000\s*\{')
    text = cut(text, r'\bswr2: soundwire@3230000\s*\{')
else:
    sys.exit('unknown mode')

out_path.write_text(text)
print('variant written:', out_path, mode)
