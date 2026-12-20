#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
echo "=== dtbo 头 64 字节 ==="
hexdump -C -n 64 /tmp/dtbo.img
echo "=== 是否含 FDT magic d00dfeed ==="
python3 -c "
d=open(\"/tmp/dtbo.img\",\"rb\").read()
print(\"size\", len(d), \"nonzero\", sum(1 for b in d[:100000] if b))
print(\"d00dfeed at\", d.find(b\"\\xd0\\x0d\\xfe\\xed\"), \"count\", d.count(b\"\\xd0\\x0d\\xfe\\xed\"))
print(\"android dtbo magic d7b7ab1e:\", d[:4].hex())
"
'
echo DTBO_HEAD_CHECK_DONE
