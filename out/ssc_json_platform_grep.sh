#!/bin/bash
echo "=== JSON 里 hw_platform / soc_id 取值 ==="
cd /home/yao14/gauguin/tmp/vendor-extract/etc/sensors/config
grep -h -A3 '"config"' *.json | grep -E "hw_platform|soc_id|platform" | sort | uniq -c | sort -rn | head -20
echo "--- 任意 platform_subtype/platform_version 出现? ---"
grep -l "platform_subtype\|platform_version" *.json | head
grep -h "subtype\|version" *.json | head -10
echo "=== sm6350_icm4x6xx_0.json 开头 ==="
head -40 sm6350_icm4x6xx_0.json
echo "=== hexagonrpcd 源码 socinfo 处理 ==="
grep -rn "SOCINFO\|socinfo\|plat_subtype\|platform_version\|platform_subtype" /home/yao14/gauguin/dl/hexagonrpc-main/hexagonrpcd/ | head -20
echo "=== hexagonfs_plat_subtype_name.c ==="
sed -n '1,80p' /home/yao14/gauguin/dl/hexagonrpc-main/hexagonrpcd/hexagonfs_plat_subtype_name.c
echo SOCINFO_GREP_DONE
