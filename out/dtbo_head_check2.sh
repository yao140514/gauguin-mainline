#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
dd if=/dev/sde45 of=/tmp/dtbo.img bs=1M status=none
ls -la /tmp/dtbo.img
hexdump -C -n 64 /tmp/dtbo.img | head -4
python3 - <<"PY"
d=open("/tmp/dtbo.img","rb").read()
print("size", len(d), "nonzero_first_100k", sum(1 for b in d[:100000] if b))
print("fdt count", d.count(b"\xd0\x0d\xfe\xed"), "first at", d.find(b"\xd0\x0d\xfe\xed"))
print("head:", d[:8].hex())
PY
'
echo DTBO_HEAD_CHECK2_DONE
