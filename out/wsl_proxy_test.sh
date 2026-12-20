#!/bin/bash
GW=$(ip route show default | awk '{print $3}')
echo "GW=$GW"
echo "--- try gw:7897 ---"
curl -s -m 8 -x http://$GW:7897 -o /dev/null -w "github via gw proxy: %{http_code}\n" https://github.com || echo "gw proxy fail"
echo "--- try 127.0.0.1:7897 ---"
curl -s -m 5 -x http://127.0.0.1:7897 -o /dev/null -w "github via localhost proxy: %{http_code}\n" https://github.com || echo "localhost proxy fail"
echo "--- direct ---"
curl -s -m 8 -o /dev/null -w "github direct: %{http_code} speed=%{speed_download}\n" https://github.com || echo "direct fail"
echo "--- tools ---"
for t in git curl aarch64-linux-gnu-gcc clang iasl nasm dtc gettext python3; do
  printf "%-24s %s\n" "$t" "$(command -v $t || echo MISSING)"
done
dpkg -l uuid-dev 2>/dev/null | tail -1
echo PROXY_TEST_DONE
