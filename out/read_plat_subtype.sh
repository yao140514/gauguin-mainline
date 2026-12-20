#!/bin/bash
cd /home/yao14/gauguin/dl/hexagonrpc-main
echo "=== 引用 plat_subtype_name_ops ==="
grep -rn "plat_subtype_name_ops\|plat_subtype" hexagonrpcd/*.c hexagonrpcd/*.h | grep -v hexagonfs_plat_subtype_name.c | head
echo "=== 完整 hexagonfs_plat_subtype_name.c ==="
sed -n '60,140p' hexagonrpcd/hexagonfs_plat_subtype_name.c
echo "=== rpcd_builder.c 180-260 ==="
sed -n '180,270p' hexagonrpcd/rpcd_builder.c
echo "=== hexagonfs_plat_subtype_name 在构建中的引用 ==="
grep -rn "plat_subtype" hexagonrpcd/meson.build hexagonrpcd/Android.bp
echo PLAT_SUBTYPE_DONE
