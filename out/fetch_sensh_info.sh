#!/bin/bash
echo "=== flamingradian/sensh API ==="
curl -sS --connect-timeout 8 --max-time 30 https://api.github.com/repos/flamingradian/sensh 2>&1 | grep -E '"full_name"|"default_branch"|"description"|"message"' | head -5
echo "=== pmaports APKBUILD: hexagonrpcd ==="
for p in community/hexagonrpcd/APKBUILD main/hexagonrpcd/APKBUILD; do
  curl -sS --connect-timeout 8 --max-time 25 -o /tmp/$RANDOM.apkbuild -w "$p http=%{http_code}\n" \
    "https://gitlab.com/postmarketOS/pmaports/-/raw/master/$p" 2>&1
done
echo "=== 搜索 pmaports 中 hexagonrpcd ==="
curl -sS --connect-timeout 8 --max-time 25 "https://gitlab.com/api/v4/projects/postmarketOS%2Fpmaports/repository/tree?path=community&per_page=100&page=1" 2>&1 | tr ',' '\n' | grep -oE '"name":"[^"]*"' | grep -iE "hexagon|ssc|sensor" | head
echo "=== pmaports iio-sensor-proxy APKBUILD ==="
curl -sS --connect-timeout 8 --max-time 25 "https://gitlab.com/postmarketOS/pmaports/-/raw/master/community/iio-sensor-proxy/APKBUILD" 2>&1 | head -60
echo SENSH_INFO_DONE
