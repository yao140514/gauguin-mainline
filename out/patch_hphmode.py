#!/usr/bin/env python3
# 1) 让 RX HPH Mode 控件选择 CLS_H_NORMAL(0) 时保持 NORMAL，而不是偷偷改成 CLS_AB
#    （vendor 默认 hph_mode=0=NORMAL；听筒路径不加这个控件，靠默认值）
import shutil

P = "/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c"
BAK = P + ".bak-hphmode"
shutil.copy2(P, BAK)
print("backup ->", BAK)

src = open(P, encoding="utf-8").read()
old = """	mode_val = ucontrol->value.enumerated.item[0];

	if (!mode_val)
		mode_val = CLS_AB;

	if (mode_val == wcd937x->hph_mode)
		return 0;
"""
new = """	mode_val = ucontrol->value.enumerated.item[0];

	if (mode_val == wcd937x->hph_mode)
		return 0;
"""
assert src.count(old) == 1, "pattern not found / not unique"
src = src.replace(old, new, 1)
open(P, "w", encoding="utf-8").write(src)
print("hph_mode put patched")
