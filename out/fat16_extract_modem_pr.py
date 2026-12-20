#!/usr/bin/env python3
# 从 modem 分区镜像提取 image/modem_pr 目录到 /home/yao14/gauguin/modem_pr_dump
import struct, os

IMG = '/home/yao14/gauguin/modem_part.img'
OUT = '/home/yao14/gauguin/modem_pr_dump'
data = open(IMG, 'rb').read()

bps = struct.unpack_from('<H', data, 11)[0]
spc = data[13]
rsvd = struct.unpack_from('<H', data, 14)[0]
nfats = data[16]
root_ent = struct.unpack_from('<H', data, 17)[0]
spf = struct.unpack_from('<H', data, 22)[0]

fat_off = rsvd * bps
root_off = (rsvd + nfats * spf) * bps
root_size = root_ent * 32
data_start = root_off + root_size
cluster_size = bps * spc
fat = data[fat_off:fat_off + spf * bps]

def next_cluster(c):
    return struct.unpack_from('<H', fat, c * 2)[0]

def read_chain(start, size=None):
    out = bytearray()
    c = start
    seen = set()
    while 2 <= c < 0xFFF8 and c not in seen:
        seen.add(c)
        out += data[data_start + (c - 2) * cluster_size: data_start + (c - 1) * cluster_size]
        if size is not None and len(out) >= size:
            break
        c = next_cluster(c)
    return bytes(out[:size]) if size is not None else bytes(out)

def parse_dir(buf):
    entries = []
    lfn = []
    i = 0
    while i + 32 <= len(buf):
        e = buf[i:i+32]; i += 32
        if e[0] == 0: break
        if e[0] == 0xE5:
            lfn = []; continue
        attr = e[11]
        if attr == 0x0F:
            part = e[1:11] + e[14:26] + e[28:32]
            lfn.append(part.decode('utf-16le', errors='replace').split('\x00')[0])
            continue
        name = e[0:8].decode('ascii', errors='replace').rstrip()
        ext = e[8:11].decode('ascii', errors='replace').rstrip()
        longname = ''.join(reversed(lfn)) if lfn else ''
        lfn = []
        if name in ('.', '..'):
            continue
        clus = struct.unpack_from('<H', e, 26)[0]
        size = struct.unpack_from('<I', e, 28)[0]
        entries.append((longname if longname else (name + '.' + ext if ext else name), attr, clus, size))
    return entries

def walk_dir(dir_entries, dest, prefix=''):
    for name, attr, clus, size in dir_entries:
        isdir = bool(attr & 0x10)
        if isdir:
            if clus >= 2:
                sub = read_chain(clus)
                subents = parse_dir(sub)
            else:
                subents = []
            print(f"[D] {prefix}{name}/ ({len(subents)} entries)")
            os.makedirs(os.path.join(dest, name), exist_ok=True)
            walk_dir(subents, os.path.join(dest, name), prefix + name + '/')
        else:
            print(f"    {prefix}{name} size={size}")
            with open(os.path.join(dest, name), 'wb') as f:
                f.write(read_chain(clus, size) if size else b'')

root = parse_dir(data[root_off:root_off + root_size])
# 找 image 目录并进入
img_entry = [e for e in root if e[1] & 0x10 and e[0].lower() == 'image']
assert img_entry, "no image dir"
img_ents = parse_dir(read_chain(img_entry[0][2]))
mpr = [e for e in img_ents if e[1] & 0x10 and e[0].lower() == 'modem_pr']
assert mpr, "no modem_pr dir"
os.makedirs(OUT, exist_ok=True)
mpr_ents = parse_dir(read_chain(mpr[0][2]))
print("=== image/modem_pr 内容 ===")
walk_dir(mpr_ents, OUT, 'modem_pr/')
print("EXTRACT_DONE", OUT)
