#!/bin/bash
set -u
ASK=/tmp/_askpass.sh
cp /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/_askpass.sh "$ASK"
sed -i 's/\r$//' "$ASK"
chmod +x "$ASK"

[ -f "$HOME/.ssh/id_ed25519" ] || ssh-keygen -t ed25519 -N '' -f "$HOME/.ssh/id_ed25519" -q

export SSH_ASKPASS="$ASK" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
setsid -w ssh -o StrictHostKeyChecking=accept-new -o PreferredAuthentications=password -o PubkeyAuthentication=no root@192.168.0.49 "mkdir -p /root/.ssh; cat >> /root/.ssh/authorized_keys" < "$HOME/.ssh/id_ed25519.pub"
echo "copy-key rc=$?"

unset SSH_ASKPASS SSH_ASKPASS_REQUIRE
ssh -o BatchMode=yes -o ConnectTimeout=8 root@192.168.0.49 "uname -a; uptime; ip -4 addr show wlan0 | grep inet"
echo "key-auth rc=$?"
