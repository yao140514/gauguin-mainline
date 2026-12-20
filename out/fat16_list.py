#!/usr/bin/env python3
# 解析 4K 扇区 FAT16 的 modem 分区镜像，输出目录树
import struct, sys

IMG = '/home/yao14/gauguin/modem_part.img'
data = open(IMG, 'rb').read()

bps = struct.unpack_from('<H', data, 11)[0]
spc = data[13]
rsvd = struct.unpack_from('<H', data, 14)[0]
nfats = data[16]
root_ent = struct.unpack_from('<H', data, 17)[0]
spf = struct.unpack_from('<H', data, 22)[0]
total_sect = struct.unpack_from('<I', data, 32)[0]
print(f"bps={bps} spc={spc} rsvd={rsvd} nfats={nfats} root_ent={root_ent} spf={spf} total={total_sect}")

fat_off = rsvd * bps
root_off = (rsvd + nfats * spf) * bps
root_size = root_ent * 32
data_start = root_off + root_size
cluster_size = bps * spc

fat = data[fat_off:fat_off + spf * bps]
def next_cluster(c):
    return struct.unpack_from('<H', fat, c * 2)[0]

def read_chain(start, size):
    out = bytearray()
    c = start
    seen = set()
    while 2 <= c < 0xFFF8 and c not in seen:
        seen.add(c)
        off = data_start + (c - 2) * cluster_size
        out += data[off:off + cluster_size]
        if size is not None and len(out) >= size:
            break
        c = next_cluster(c)
    return bytes(out[:size]) if size is not None else bytes(out)

def parse_dir(buf, prefix):
    i = 0
    lfn = []
    entries = []
    while i + 32 <= len(buf):
        e = buf[i:i+32]
        i += 32
        if e[0] == 0:
            break
        if e[0] == 0xE5:
            lfn = []
            continue
        attr = e[11]
        if attr == 0x0F:
            # LFN: 13 chars UTF-16LE
            part = e[1:11] + e[14:26] + e[28:32]
            s = part.decode('utf-16le', errors='replace').split('\x00')[0]
            lfn.append(s)
            continue
        name = e[0:8].decode('ascii', errors='replace').rstrip()
        ext = e[8:11].decode('ascii', errors='replace').rstrip()
        longname = ''.join(reversed(lfn)) if lfn else ''
        lfn = []
        if name in ('.', '..') :
            continue
        clus = struct.unpack_from('<H', e, 26)[0]
        size = struct.unpack_from('<I', e, 28)[0]
        full = f"{name}.{ext}" if ext else name
        entries.append((full, longname, attr, clus, size))
    return entries

def walk(entries, prefix, depth=0):
    for name, longname, attr, clus, size in entries:
        disp = longname if longname else name
        isdir = bool(attr & 0x10)
        print("  " * depth + f"{'[D]' if isdir else '   '} {disp} (8.3={name}) size={size} clus={clus}")
        if isdir and depth < 3:
            sub = read_chain(clus, None) if clus >= 2 else data[root_off:root_off+root_size]
            walk(parse_dir(sub, disp), disp, depth + 1)

root_entries = parse_dir(data[root_off:root_off + root_size], '')
print("=== 根目录 ===")
walk(root_entries, '')
print("LIST_DONE")
