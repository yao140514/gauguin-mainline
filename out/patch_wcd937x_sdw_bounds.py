#!/usr/bin/env python3
# 修复 wcd937x-sdw.c probe 中 master_ch_mask 循环越界覆盖 rx_ch_info[0].ch_mask 的 bug
import os, shutil

p = '/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x-sdw.c'
bak = p + '.bak-chmask'
if not os.path.exists(bak):
    shutil.copy2(p, bak)
    print('backup ->', bak)

lines = open(p, 'r', encoding='utf-8').read().splitlines(keepends=True)

out = []
state = None   # 'tx' or 'rx'
patched = 0
for ln in lines:
    if 'wcd->ch_info = &wcd937x_sdw_tx_ch_info[0];' in ln:
        state = 'tx'
    elif 'wcd->ch_info = &wcd937x_sdw_rx_ch_info[0];' in ln:
        state = 'rx'
    if state and 'for (i = 0; i < master_ch_mask_size; i++)' in ln:
        indent = ln[:len(ln) - len(ln.lstrip())]
        arr = 'wcd937x_sdw_%s_ch_info' % state
        if state == 'tx':
            newln = (indent + 'for (i = 0; i < master_ch_mask_size &&\n'
                     + indent + '        i < ARRAY_SIZE(' + arr + '); i++)\n')
        else:
            newln = (indent + 'for (i = 0; i < master_ch_mask_size &&\n'
                     + indent + '        i < ARRAY_SIZE(' + arr + '); i++)\n')
        out.append(newln)
        patched += 1
        state = None
        continue
    out.append(ln)

assert patched == 2, 'expected 2 patches, got %d' % patched
open(p, 'w', encoding='utf-8').write(''.join(out))
print('patched ok (%d loops)' % patched)
