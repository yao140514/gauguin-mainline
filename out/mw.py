import mmap, os, struct, sys, time

BASE = 0x3210000
LEN = 0x3000

try:
    fd = os.open('/dev/mem', os.O_RDWR | os.O_SYNC)
    m = mmap.mmap(fd, LEN, mmap.MAP_SHARED, mmap.PROT_READ | mmap.PROT_WRITE, offset=BASE)
except Exception as e:
    print("MMAP_FAIL:", e)
    sys.exit(1)

def rd(o):
    return struct.unpack('<I', m[o:o+4])[0]

def wr(o, v):
    m[o:o+4] = struct.pack('<I', v)

print("base 0x000: 0x%x" % rd(0x000))
print("before: b0 portctrl=0x%x hctrl=0x%x | b1 portctrl=0x%x hctrl=0x%x" % (
    rd(0x1124), rd(0x1134), rd(0x1164), rd(0x1174)))

wr(0x1134, 0x63)
wr(0x1174, 0x63)
print("after write: b0 hctrl=0x%x b1 hctrl=0x%x" % (rd(0x1134), rd(0x1174)))

if rd(0x1134) != 0x63:
    print("WRITE_REJECTED")
    sys.exit(2)

print("WRITE_OK")
