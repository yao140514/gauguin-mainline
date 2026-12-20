import re

HDR = '/home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x.h'
names = {}
for name, addr in re.findall(r'#define\s+(WCD937X_\w+)\s+0x([0-9A-Fa-f]{4})', open(HDR).read()):
    names[int(addr, 16)] = name

# vendor 写序列（1051.x 上电段，1070 下电段前）
vend = {}
pat = re.compile(r'(\d+\.\d+): regmap_reg_write: (\S+) reg=(\w+) val=(\w+)')
for line in open('/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/los_golden/trace_play1.txt', encoding='utf-8', errors='ignore'):
    m = pat.search(line)
    if not m or 'wcd937x' not in m.group(2):
        continue
    t = float(m.group(1))
    if t > 1060:
        continue
    vend[int(m.group(3), 16)] = int(m.group(4), 16)


def load(path):
    d = {}
    for line in open(path):
        mm = re.match(r'([0-9a-f]{4}): ([0-9a-f]{2})', line.strip())
        if mm:
            d[int(mm.group(1), 16)] = int(mm.group(2), 16)
    return d


base = '/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/rxdiag/'
idle = load(base + 'wcd_idle.txt')   # #137 idle
play = load(base + 'wcd_play.txt')   # #137 play (ULP)

print('=== registors written by vendor (play) vs mainline(#137 ULP play) ===')
for a in sorted(vend):
    print('%04x %-42s vendor=%02x  mainline_play=%s  mainline_idle=%s' % (
        a, names.get(a, '?'), vend[a],
        ('%02x' % play[a]) if a in play else '--',
        ('%02x' % idle[a]) if a in idle else '--'))

print()
print('=== mainline play!=idle (changed by mainline) not in vendor-written set ===')
for a in sorted(play):
    if play.get(a) != idle.get(a) and a not in vend:
        print('%04x %-42s mainline_play=%02x idle=%02x' % (
            a, names.get(a, '?'), play[a], idle.get(a, 0)))
