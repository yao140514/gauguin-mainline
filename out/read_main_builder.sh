#!/bin/bash
cd /home/yao14/gauguin/dl/hexagonrpc-main
echo "=== rpcd_builder.c 1-180 ==="
sed -n '25,180p' hexagonrpcd/rpcd_builder.c
echo "=== apps_std.c 写支持/方法表 ==="
grep -n "O_WRONLY\|O_RDWR\|O_CREAT\|fwrite\|fremove\|ftrunc\|fsync\|frename\|mkdir\|fopen" hexagonrpcd/apps_std.c | head -30
echo "=== apps_std.c 方法 defs 关键 ==="
grep -n "DEFINE_REMOTE\|fastrpc_function_def\|\.msg_id" hexagonrpcd/apps_std.c hexagonrpcd/interfaces/apps_std.def 2>/dev/null | head -40
echo "=== 与 0.5.0 差异文件 ==="
diff -rq ../hexagonrpc-0.5.0 . 2>/dev/null | head -30
echo MAIN_BUILDER_DONE
