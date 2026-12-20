#!/bin/sh
TS=$(date +%m%d-%H%M%S)
echo "=== NM conf ==="; cat /etc/NetworkManager/NetworkManager.conf 2>/dev/null | head -15; lsattr /etc/resolv.conf 2>/dev/null; ls /etc/NetworkManager/conf.d/ 2>/dev/null
cp /etc/resolv.conf "/etc/resolv.conf.bak-wsl-$TS"
cat > /etc/resolv.conf <<'EOF'
nameserver 223.5.5.5
nameserver 192.168.0.1
EOF
echo "=== resolv.conf now ==="; cat /etc/resolv.conf
T0=$(date +%s%N); timeout 8 getent hosts mirrors.tuna.tsinghua.edu.cn; RC=$?; T1=$(date +%s%N)
echo "getent rc=$RC ms=$(( (T1 - T0) / 1000000 ))"
echo "=== wget Release timing ==="
T0=$(date +%s%N); timeout 15 wget -q -O /dev/null https://mirrors.tuna.tsinghua.edu.cn/ubuntu/dists/noble/Release; RC=$?; T1=$(date +%s%N)
echo "wget rc=$RC ms=$(( (T1 - T0) / 1000000 ))"
echo "=== apt-get update timing ==="
T0=$(date +%s%N); timeout 150 apt-get update >/tmp/aptupd.log 2>&1; RC=$?; T1=$(date +%s%N)
echo "apt update rc=$RC s=$(( (T1 - T0) / 1000000000 ))"
tail -4 /tmp/aptupd.log
echo APTFIX_DONE
