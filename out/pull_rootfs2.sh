#!/bin/bash
H=192.168.0.56
SSH="ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes root@$H"
OUT=/home/yao14/gauguin/tmp/rootfs-20261226.tar.gz
rm -f $OUT
echo "=== tar stream pull (nice+ionice, excludes secrets) ==="
date
$SSH 'nice -n 19 ionice -c 3 tar -C / --warning=no-file-changed --exclude=./proc --exclude=./sys --exclude=./dev --exclude=./run --exclude=./tmp --exclude=./mnt --exclude=./media --exclude=./lost+found --exclude=./etc/shadow --exclude=./etc/netplan --exclude=./etc/NetworkManager/system-connections --exclude=./root/.ssh -cpf - . 2>/tmp/tar.err | nice -n 19 gzip -1'
echo "pull_rc=$?"
date
ls -la $OUT
gzip -t $OUT && echo GZIP_OK || echo GZIP_FAIL
$SSH 'tail -3 /tmp/tar.err 2>/dev/null; wc -l /tmp/tar.err 2>/dev/null'
echo PULL_ROOTFS2_DONE
