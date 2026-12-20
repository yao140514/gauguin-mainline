#!/usr/bin/env python3
# 给 DTS 的 WCD Capture BE 增加 rx_macro_echo (rxmacro dai 4) 以做回环验证
import shutil, os

p = '/home/yao14/gauguin/linux-7.3.7/arch/arm64/boot/dts/qcom/sm7225-xiaomi-gauguin.dts'
bak = p + '.bak-echo'
if not os.path.exists(bak):
    shutil.copy2(p, bak)
    print('backup ->', bak)

s = open(p, 'r', encoding='utf-8').read()
old = "\t\t\tsound-dai = <&wcd9370 1>, <&swr2 1>, <&txmacro 0>;"
new = "\t\t\tsound-dai = <&wcd9370 1>, <&swr2 1>, <&txmacro 0>, <&rxmacro 4>;"
if new in s:
    print('already patched')
elif old in s:
    s = s.replace(old, new, 1)
    open(p, 'w', encoding='utf-8').write(s)
    print('patched capture link with rxmacro echo dai')
else:
    print('ERROR: pattern not found')
