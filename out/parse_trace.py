import re, sys

path = '/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/los_golden/trace_play1.txt'
wcd = []
bol = []
pat = re.compile(r'(\d+\.\d+): regmap_reg_write: (\S+) reg=(\w+) val=(\w+)')
for line in open(path, encoding='utf-8', errors='ignore'):
    m = pat.search(line)
    if not m:
        continue
    t, name, reg, val = m.group(1), m.group(2), m.group(3), m.group(4)
    if 'wcd937x' in name:
        wcd.append((t, reg, val))
    elif 'bolero' in name:
        bol.append((t, reg, val))

print('WCD writes:', len(wcd))
for t, r, v in wcd:
    print(' ', t, 'reg=' + r, 'val=' + v)
print('BOLERO writes:', len(bol))
for t, r, v in bol:
    print(' ', t, 'reg=' + r, 'val=' + v)
