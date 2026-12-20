#!/usr/bin/env python3
"""基于当前树 DTS（v2+音量键）追加 codec v3+v4，并删掉 wcd937x 相关（=variant B，无 wcd）"""
import pathlib, re, sys

cur_path = pathlib.Path(sys.argv[1])   # 当前树 DTS (v2+volume keys)
full_path = pathlib.Path(sys.argv[2])  # gauguin-full-v4.dts
out_path = pathlib.Path(sys.argv[3])

cur = cur_path.read_text()
full = full_path.read_text()

marker = "/* gauguin sound codec v3"
i = full.index(marker)
tail = full[i:]

def find_block(text, pattern):
    m = re.search(pattern, text)
    if not m:
        print("!! not found:", pattern)
        return None
    j = text.index('{', m.start())
    depth = 0
    while j < len(text):
        c = text[j]
        if c == '{':
            depth += 1
        elif c == '}':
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

# variant B: 保留 va/rx/tx macro + swr1/2，删 wcd9370 / sdw codec 子节点 / WCD DAI links / &wcd9370
tail = cut(tail, r'&tlmm\s*\{\s*wcd_default')
tail = cut(tail, r'wcd937x_rx: codec@0,4\s*\{')
tail = cut(tail, r'wcd937x_tx: codec@0,3\s*\{')
tail = cut(tail, r'wcd9370: audio-codec-0\s*\{')
tail = cut(tail, r'wcd-playback-dai-link\s*\{')
tail = cut(tail, r'wcd-capture-dai-link\s*\{')
tail = cut(tail, r'&wcd9370\s*\{')

if "wcd9370" in tail:
    print("!! wcd9370 残留:", [l for l in tail.splitlines() if "wcd9370" in l][:5])

out = cur.rstrip("\n") + "\n\n" + tail
out_path.write_text(out)
print("written", out_path, "lines:", out.count("\n") + 1)
print("has vamacro:", "vamacro:" in out, "swr1:", "swr1:" in out, "swr2:", "swr2:" in out)
