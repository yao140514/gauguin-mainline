#!/usr/bin/env python3
"""解析 Android super 分区 LP metadata，提取指定分区镜像

用法:
    python3 lp_extract.py <super设备> [分区名...]

不带分区名时只列出分区表；带分区名时把对应分区按 extent 拼接到
/tmp/<分区名>.img（linear extent 直接读物理扇区，zero extent 跳过）。

参考 AOSP system/core/fs_mgr/liblp 结构定义（均小端、紧凑布局）。
"""
import os
import struct
import sys

GEOMETRY_MAGIC = 0x616C4467
HEADER_MAGIC = 0x414C5030
RESERVED = 4096
GEOMETRY_SIZE = 4096


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    dev = sys.argv[1]
    want = {a for a in sys.argv[2:] if not a.startswith("--")}

    f = open(dev, "rb")

    # geometry
    f.seek(RESERVED)
    geo = f.read(52)
    magic, struct_size = struct.unpack("<II", geo[:8])
    if magic != GEOMETRY_MAGIC:
        sys.exit("!! geometry magic 不符: 0x%08x" % magic)
    metadata_max_size, slot_count, logical_block_size = struct.unpack(
        "<III", geo[40:52])
    print("geometry: max_size=%d slots=%d logical_block=%d"
          % (metadata_max_size, slot_count, logical_block_size))

    # metadata slot 0：按 4K 步长扫描 LP header magic（不同厂商布局略有差异）
    slot0 = None
    scan_end = RESERVED + GEOMETRY_SIZE + metadata_max_size * slot_count + 4096
    for cand in range(RESERVED + GEOMETRY_SIZE, scan_end, 4096):
        f.seek(cand)
        m = struct.unpack("<I", f.read(4))[0]
        if m == HEADER_MAGIC:
            slot0 = cand
            break
    if slot0 is None:
        sys.exit("!! 找不到 LP metadata header")
    print("metadata slot0 @ 0x%x" % slot0)
    f.seek(slot0)
    hdr = f.read(256)
    magic, major, minor, header_size = struct.unpack("<IHHI", hdr[:12])
    if magic != HEADER_MAGIC:
        sys.exit("!! header magic 不符: 0x%08x" % magic)
    tables_size = struct.unpack("<I", hdr[44:48])[0]
    p_off, p_num, p_sz = struct.unpack("<III", hdr[80:92])
    e_off, e_num, e_sz = struct.unpack("<III", hdr[92:104])
    print("header: v%d.%d header_size=%d tables=%d partitions=%d extents=%d"
          % (major, minor, header_size, tables_size, p_num, e_num))

    tables_start = slot0 + header_size
    f.seek(tables_start + p_off)
    parts = f.read(p_num * p_sz)
    f.seek(tables_start + e_off)
    exts = f.read(e_num * e_sz)

    def ext_at(i):
        off = i * e_sz
        return struct.unpack("<QIQI", exts[off:off + 24])

    table = []
    for i in range(p_num):
        base = i * p_sz
        name = parts[base:base + 36].rstrip(b"\0").decode(errors="replace")
        attrs, first, num, grp = struct.unpack(
            "<IIII", parts[base + 36:base + 52])
        sectors = 0
        for k in range(first, first + num):
            n, ttype, tdata, tsrc = ext_at(k)
            if ttype == 0:
                sectors += n
        table.append((name, sectors, first, num))
        print("%-24s %8.1f MiB  extents=%d" % (name, sectors * 512 / 1048576,
                                               num))

    for name, sectors, first, num in table:
        if name not in want:
            continue
        if "--extents" in sys.argv:
            # 只打印物理 extent（用于 ssh+dd 流式提取，避免写 tmpfs）
            for k in range(first, first + num):
                n, ttype, tdata, tsrc = ext_at(k)
                print("%s extent %d: sector=%d count=%d type=%d"
                      % (name, k - first, tdata, n, ttype))
            continue
        out_path = "/tmp/%s.img" % name
        print("提取 %s -> %s (%.1f MiB)" % (name, out_path,
                                           sectors * 512 / 1048576))
        written = 0
        with open(out_path, "wb") as out:
            for k in range(first, first + num):
                n, ttype, tdata, tsrc = ext_at(k)
                if ttype != 0:
                    out.seek(out.tell() + n * 512)
                    continue
                f.seek(tdata * 512)
                remain = n * 512
                while remain:
                    chunk = f.read(min(remain, 8 << 20))
                    if not chunk:
                        sys.exit("!! 读取越界")
                    out.write(chunk)
                    remain -= len(chunk)
                    written += len(chunk)
        os.system("sync")
        print("完成 %s: %d 字节" % (out_path, written))


if __name__ == "__main__":
    main()
