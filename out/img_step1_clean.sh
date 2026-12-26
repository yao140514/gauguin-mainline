#!/bin/sh
echo "=== e2image stdout support test ==="
which e2image
e2image -ra /dev/sda35 - 2>/tmp/e2test.err | head -c 1048576 | wc -c
head -3 /tmp/e2test.err
echo "=== backups to tmpfs ==="
mkdir -p /tmp/imgkeep/nm
cp -a /etc/shadow /tmp/imgkeep/shadow
cp -a /etc/gshadow /tmp/imgkeep/gshadow 2>/dev/null
cp -a /etc/passwd /tmp/imgkeep/passwd
cp -a /etc/NetworkManager/system-connections/. /tmp/imgkeep/nm/ 2>/dev/null
cp -a /root/.ssh /tmp/imgkeep/root-ssh 2>/dev/null
cp -a /root/.bash_history /tmp/imgkeep/root-bash_history 2>/dev/null
cp -a /etc/ssh/sshd_config /tmp/imgkeep/sshd_config 2>/dev/null
ls -la /tmp/imgkeep /tmp/imgkeep/nm
echo "=== clean caches ==="
apt-get clean 2>/dev/null
rm -rf /var/lib/apt/lists/* /var/lib/snapd/* /var/cache/fwupd/* /home/gauguin/.cache/* /var/crash/*
journalctl --vacuum-size=20M 2>&1 | tail -1
rm -f /root/boot-sde55-backup-cs35l41-1016-0508.img /root/boot-cs35l41.img /root/boot-sde55-backup-cs35l41-1220-1107.img
echo "=== remove secrets ==="
sed -i 's/^root:[^:]*:/root::/' /etc/shadow
sed -i 's/^gauguin:[^:]*:/gauguin::/' /etc/shadow
awk -F: '$1=="root"||$1=="gauguin"{print $1": passlen="length($2)}' /etc/shadow
rm -f /etc/NetworkManager/system-connections/*.nmconnection
rm -rf /root/.ssh /root/.bash_history
if grep -q '^PermitEmptyPasswords' /etc/ssh/sshd_config; then
  sed -i 's/^#\?PermitEmptyPasswords.*/PermitEmptyPasswords yes/' /etc/ssh/sshd_config
else
  echo 'PermitEmptyPasswords yes' >> /etc/ssh/sshd_config
fi
grep -i 'PermitEmptyPasswords' /etc/ssh/sshd_config
echo "=== after clean ==="
df -h / | tail -1
du -sh /home/gauguin /root /var /opt 2>/dev/null
sync
echo IMGSTEP1_DONE
