#!/bin/bash
R=/home/yao14/gauguin/ubuntu/root
echo "== sources =="
grep -n 'URIs' $R/etc/apt/sources.list.d/ubuntu.sources | head -3
echo "== chroot fix+install =="
sudo chroot $R /bin/bash -c 'export DEBIAN_FRONTEND=noninteractive; apt-get -f install -y > /tmp/fix.log 2>&1; echo FIXRC=$?; tail -4 /tmp/fix.log; apt-get install -y openssh-server alsa-utils python3 rfkill iputils-ping > /tmp/apt2.log 2>&1; echo RC=$?; tail -4 /tmp/apt2.log; which sshd amixer python3'
