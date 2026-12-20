#!/usr/bin/env python3
p = '/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/backup/userdata_ubuntu_1219c_20261219.img'
seam = 3078619136
dup = 96256
f = open(p, 'rb')
for name, off in [('seam-dup', seam - dup), ('seam', seam), ('seam+dup', seam + dup), ('head(0)', 0)]:
    f.seek(off)
    chunk = f.read(1048576)
    zeros = chunk.count(0)
    print(f"{name:10s} off={off} 1MiB zeros={zeros} first64={chunk[:64].hex()}")
# 查 seam-dup 到 seam 这段 96KB 是否全零
f.seek(seam - dup)
blk = f.read(dup)
print("block[seam-dup:seam] zeros:", blk.count(0), "of", dup)
# 打印 3 处 4KB 采样点的 hash 供比对
import hashlib
for name, off in [('a', seam - dup), ('b', seam), ('c', seam + dup)]:
    f.seek(off)
    print(name, off, hashlib.sha256(f.read(1048576)).hexdigest())
f.close()
