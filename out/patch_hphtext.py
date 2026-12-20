#!/usr/bin/env python3
# 修复 wcd937x RX HPH Mode 枚举文本表错位（与 enum wcd_clsh_mode 对齐）
import pathlib
p = pathlib.Path('/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.c')
s = p.read_text()

old = '''static const char * const rx_hph_mode_mux_text[] = {
\t"CLS_H_NORMAL", "CLS_H_INVALID", "CLS_H_HIFI", "CLS_H_LP", "CLS_AB",
\t"CLS_H_LOHIFI", "CLS_H_ULP", "CLS_AB_LP", "CLS_AB_HIFI",
};'''
new = '''static const char * const rx_hph_mode_mux_text[] = {
\t"CLS_H_NORMAL", "CLS_H_HIFI", "CLS_H_LP", "CLS_AB", "CLS_H_LOHIFI",
\t"CLS_H_ULP", "CLS_AB_HIFI", "CLS_AB_LP", "CLS_AB_LOHIFI",
};'''
if old in s:
    s = s.replace(old, new, 1)
    print("TEXT_TABLE_PATCHED")
elif '"CLS_H_NORMAL", "CLS_H_HIFI", "CLS_H_LP"' in s:
    print("TEXT_TABLE_ALREADY")
else:
    raise SystemExit("text table not found")

old2 = '''\tcase CLS_AB_LP:
\tcase CLS_AB_HIFI:
\t\twcd937x->hph_mode = mode_val;'''
new2 = '''\tcase CLS_AB_LP:
\tcase CLS_AB_HIFI:
\tcase CLS_AB_LOHIFI:
\t\twcd937x->hph_mode = mode_val;'''
if old2 in s:
    s = s.replace(old2, new2, 1)
    print("PUT_CASE_PATCHED")
else:
    print("PUT_CASE_SKIP_OR_ALREADY")

p.write_text(s)
print("DONE")
