#!/bin/bash
set -e
R=/home/yao14/gauguin/ubuntu/root

echo "== backup tree =="
if [ ! -d /home/yao14/gauguin/ubuntu/root.bak-1219 ]; then
    sudo cp -a $R /home/yao14/gauguin/ubuntu/root.bak-1219
    echo backup_done
fi

echo "== binfmt qemu-aarch64 =="
if [ ! -e /proc/sys/fs/binfmt_misc/qemu-aarch64 ]; then
    sudo python3 -c "open('/proc/sys/fs/binfmt_misc/register','w').write(r':qemu-aarch64:M::\x7f\x45\x4c\x46\x02\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x02\x00\xb7\x00:\xff\xff\xff\xff\xff\xff\xff\x00\xff\xff\xff\xff\xff\xff\xff\xff\xfe\xff\xff\xff:/usr/bin/qemu-aarch64-static:F' + '\n')"
fi
ls /proc/sys/fs/binfmt_misc/ | grep -i qemu || { echo NO_BINFMT; exit 1; }

echo "== resolv + apt mirror =="
sudo cp /etc/resolv.conf $R/etc/resolv.conf
sudo sed -i 's#http://ports.ubuntu.com/ubuntu-ports/#https://mirrors.tuna.tsinghua.edu.cn/ubuntu-ports/#g' $R/etc/apt/sources.list.d/ubuntu.sources 2>/dev/null || true
sudo sed -i 's#http://ports.ubuntu.com/ubuntu-ports/#https://mirrors.tuna.tsinghua.edu.cn/ubuntu-ports/#g' $R/etc/apt/sources.list 2>/dev/null || true
head -8 $R/etc/apt/sources.list.d/ubuntu.sources

echo "== mounts =="
for d in proc sys dev dev/pts; do
    [ -d $R/$d ] || sudo mkdir -p $R/$d
    mountpoint -q $R/$d || sudo mount --bind /$d $R/$d
done

echo "== chroot apt install =="
sudo chroot $R /bin/bash -c 'export DEBIAN_FRONTEND=noninteractive; apt-get update >/tmp/apt.log 2>&1; apt-get install -y openssh-server alsa-utils python3 rfkill iputils-ping >>/tmp/apt.log 2>&1; echo INSTALL_RC=$?; tail -3 /tmp/apt.log; which sshd amixer python3; ls /etc/ssh/ssh_host_* 2>/dev/null | head -3'
echo "== done =="
