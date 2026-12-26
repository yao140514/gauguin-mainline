#!/bin/bash
echo "=== wsl apt sources ==="
grep -rhv '^#' /etc/apt/sources.list /etc/apt/sources.list.d/ 2>/dev/null | grep -v '^$' | head -8
echo "=== wsl proxy env ==="
env | grep -i proxy | head -5
echo "=== wsl resolv ==="
cat /etc/resolv.conf | head -5
echo "=== wsl curl release timing ==="
curl -sI -m 10 -o /dev/null -w "http=%{http_code} dns=%{time_namelookup} conn=%{time_connect} total=%{time_total} speed=%{speed_download}\n" http://ports.ubuntu.com/ubuntu-ports/dists/noble/Release
echo WSLCHK_DONE
