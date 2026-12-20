#!/usr/bin/env python3
import os
p = '/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/backup/userdata_ubuntu_1219c_20261219.img'
seam = 3078619136           # 3,078,619,136 (旧文件大小 / 续传应从这开始)
dup = 96256
bad_end = seam + dup        # 3,078,715,392
total = os.path.getsize(p)
exp_total = 4831741952
print("size before:", total)

f = open(p, 'r+b')
# 1) 验证重复段：file[seam:seam+dup] 应 == file[bad_end:bad_end+dup]
f.seek(seam); a = f.read(dup)
f.seek(bad_end); b = f.read(dup)
print("dup region equal:", a == b, "len", len(a), len(b))

if a == b:
    # 2) 原地左移 [bad_end, total) -> [seam, ...)
    buf = 8 * 1024 * 1024
    rpos = bad_end; wpos = seam; remain = total - bad_end
    while remain > 0:
        n = min(buf, remain)
        f.seek(rpos); data = f.read(n)
        f.seek(wpos); f.write(data)
        rpos += n; wpos += n; remain -= n
    new_total = seam + (total - bad_end)
    f.truncate(new_total)
    print("shifted. new size:", new_total, "expected:", exp_total)
else:
    print("MISMATCH - not fixing")
f.close()
print("final size:", os.path.getsize(p))
