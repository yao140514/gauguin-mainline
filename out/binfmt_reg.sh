#!/bin/bash
if [ ! -e /proc/sys/fs/binfmt_misc/qemu-aarch64 ]; then
    sudo python3 -c "open('/proc/sys/fs/binfmt_misc/register','w').write(r':qemu-aarch64:M::\x7f\x45\x4c\x46\x02\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x02\x00\xb7\x00:\xff\xff\xff\xff\xff\xff\xff\x00\xff\xff\xff\xff\xff\xff\xff\xff\xfe\xff\xff\xff:/usr/bin/qemu-aarch64-static:F' + '\n')" 2>&1 | head -2
fi
ls /proc/sys/fs/binfmt_misc/ | grep -i qemu
