#!/usr/bin/env python3
"""解析 Android super (LP metadata) 分区表：列出逻辑分区与物理 extent。"""
import struct, sys

SUPER_META = sys.argv[1] if len(sys.argv) > 1 else "/home/yao14/gauguin/tmp/super_meta.bin"
data = open(SUPER_META, "rb").read()

def find_all(buf, pat):
    out, i = [], 0
    while True:
        j = buf.find(pat, i)
        if j < 0: break
        out.append(j); i = j + 1
    return out

# Geometry magic at offset 4096
geo_off = 4096
magic, struct_size = struct.unpack_from("<II", data, geo_off)
print(f"geometry @ {geo_off}: magic={magic:#x} struct_size={struct_size}")
metadata_max_size, metadata_slot_count, logical_block_size = struct.unpack_from("<III", data, geo_off + 40)
print(f"metadata_max_size={metadata_max_size} slot_count={metadata_slot_count} block={logical_block_size}")

# find header magic 0x414C5030
hdr_pos = find_all(data, b"\x30\x50\x4C\x41")
print("header magic positions:", hdr_pos[:8])
for hp in hdr_pos[:4]:
    try:
        magic, major, minor, header_size = struct.unpack_from("<IHHI", data, hp)
        tables_size = struct.unpack_from("<I", data, hp + 44)[0]
        t = hp + 80
        p_off, p_num, p_es = struct.unpack_from("<III", data, t)
        e_off, e_num, e_es = struct.unpack_from("<III", data, t + 12)
        g_off, g_num, g_es = struct.unpack_from("<III", data, t + 24)
        if not (p_es == 52 and e_es == 24 and p_num < 100):
            continue
        print(f"\nheader @ {hp}: ver {major}.{minor} hsize={header_size} tables={tables_size}")
        print(f" partitions: off={p_off} num={p_num} es={p_es}; extents: off={e_off} num={e_num} es={e_es}; groups: off={g_off} num={g_num} es={g_es}")
        ptab = hp + p_off; etab = hp + e_off
        for i in range(p_num):
            base = ptab + i * p_es
            name = data[base:base+36].split(b"\0")[0].decode()
            attrs, first_ext, num_ext, grp = struct.unpack_from("<IIII", data, base + 36)
            exts = []
            total = 0
            for k in range(num_ext):
                eb = etab + (first_ext + k) * e_es
                num_sectors, ttype, tdata, tsrc = struct.unpack_from("<QIQI", data, eb)
                exts.append((num_sectors, ttype, tdata, tsrc))
                total += num_sectors
            print(f"  {name}: {total*512/1024/1024:.1f} MB  attrs={attrs:#x} grp={grp} extents={exts}")
        break
    except Exception as ex:
        print("parse err", ex)
