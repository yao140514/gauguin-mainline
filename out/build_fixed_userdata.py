#!/usr/bin/env python3
import os, time
base = '/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/backup/'
src = base + 'userdata_ubuntu_1219c_20261219.img'
dst = base + 'userdata_ubuntu_1219c_20261219.fixed.img'
seam = 3078619136          # old partial size (= append position)
dup = 96256
bad_end = seam + dup
exp = 4831741952
t0 = time.time()
fsize = os.path.getsize(src)
print("src size:", fsize)

f = open(src, 'rb')
# 校验：旧尾部 [seam-dup, seam) 应等于 追加开头 [seam, seam+dup)
f.seek(seam - dup); a = f.read(dup)
f.seek(seam); b = f.read(dup)
print("overlap equal:", a == b)
if a != b:
    raise SystemExit("MISMATCH: overlap not equal")

g = open(dst, 'wb')
CH = 8 * 1024 * 1024
# head [0, seam)
f.seek(0); left = seam
while left > 0:
    n = min(CH, left); g.write(f.read(n)); left -= n
# tail [bad_end, fsize)
f.seek(bad_end); left = fsize - bad_end
while left > 0:
    n = min(CH, left); g.write(f.read(n)); left -= n
g.close(); f.close()
print("fixed size:", os.path.getsize(dst), "expected:", exp, "elapsed %.1fs" % (time.time() - t0))
if os.path.getsize(dst) != exp:
    raise SystemExit("SIZE MISMATCH")
print("OK")
