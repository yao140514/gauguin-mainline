#!/usr/bin/env python3
# 计算设备端修改后 superblock (RECOVER 位已清) 的 s_checksum
import struct

def make_table():
    poly = 0x82F63B78
    t = []
    for i in range(256):
        c = i
        for _ in range(8):
            c = (c >> 1) ^ poly if (c & 1) else (c >> 1)
        t.append(c)
    return t
T = make_table()

def crc32c_raw(data, init=0xFFFFFFFF):
    c = init
    for b in data:
        c = T[(c ^ b) & 0xFF] ^ (c >> 8)
    return c & 0xFFFFFFFF

# 1) 用 e2fsck 修好的镜像验证算法
p_fixed = '/home/yao14/userdata_fix.img'
with open(p_fixed, 'rb') as f:
    f.seek(1024); sb_f = bytearray(f.read(1024))
stored_f = struct.unpack('<I', sb_f[0x3FC:0x400])[0]
raw = crc32c_raw(sb_f[:0x3FC])
print("fixed: stored=0x%08x raw=0x%08x raw^ffffffff=0x%08x" % (stored_f, raw, raw ^ 0xFFFFFFFF))
print("fixed match raw:", stored_f == raw, " match xor:", stored_f == (raw ^ 0xFFFFFFFF))

# 2) 原备份镜像的 sb：清 RECOVER 位(0x4) in s_feature_incompat @0x60
p_orig = '/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/backup/userdata_ubuntu_1219c_20261219.img'
with open(p_orig, 'rb') as f:
    f.seek(1024); sb_o = bytearray(f.read(1024))
feat = struct.unpack('<I', sb_o[0x60:0x64])[0]
print("orig feature_incompat=0x%08x -> 0x%08x" % (feat, feat & ~0x4))
sb_o[0x60:0x64] = struct.pack('<I', feat & ~0x4)
stored_o = struct.unpack('<I', sb_o[0x3FC:0x400])[0]
print("orig stored csum=0x%08x" % stored_o)
new_raw = crc32c_raw(sb_o[:0x3FC])
new_val = new_raw if stored_f == raw else (new_raw ^ 0xFFFFFFFF)
print("new csum=0x%08x" % new_val)
b = struct.pack('<I', new_val)
print("bytes:", b.hex())
octs = ''.join('\\%03o' % x for x in b)
print("printf str:", octs)
