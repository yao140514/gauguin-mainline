#!/bin/bash
WS=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
echo "=== device samples ==="
$SSH 'bash -s' < $WS/out/remote_sample_hash.sh
echo "=== PC current file samples ==="
python3 - <<'PY'
import hashlib
p='/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/backup/userdata_ubuntu_1219c_20261219.img'
offs=[0,1073741824,3078522880,3078619136,3078715392,4800000000,4830693376]
f=open(p,'rb')
for o in offs:
    f.seek(o)
    print(o, hashlib.sha256(f.read(1048576)).hexdigest())
f.close()
PY
echo VERIFY_SAMPLE_DONE
