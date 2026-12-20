#!/bin/sh
TS=$(date +%m%d-%H%M%S)
F=/etc/apt/sources.list.d/ubuntu.sources
cp "$F" "$F.bak-$TS"
echo "=== before ==="; grep -n "URIs\|Suites" $F
sed -i 's#https://mirrors.tuna.tsinghua.edu.cn/ubuntu/#https://mirrors.tuna.tsinghua.edu.cn/ubuntu-ports/#g' $F
echo "=== after ==="; grep -n "URIs\|Suites" $F
T0=$(date +%s%N); timeout 150 apt-get update >/tmp/aptupd2.log 2>&1; RC=$?; T1=$(date +%s%N)
echo "apt update rc=$RC s=$(( (T1 - T0) / 1000000000 ))"
tail -6 /tmp/aptupd2.log
echo APTFIX2_DONE
