#!/bin/bash
D=/home/yao14/gauguin/modem_pr_dump
echo "=== 大小与文件数 ==="
du -sh $D
find $D -type f | wc -l
echo "=== 顶层结构 ==="
find $D -maxdepth 3 -type d | head -30
echo "=== configs 下的目录（前 40）==="
find $D/mcfg/configs -maxdepth 2 -type d 2>/dev/null | head -40
echo "=== 各目录文件计数 ==="
for x in mcfg so; do echo "$x: $(find $D/$x -type f 2>/dev/null | wc -l) files, $(du -sh $D/$x 2>/dev/null | cut -f1)"; done
echo "=== tqftpserv 源码位置 ==="
ls -d /home/yao14/gauguin/dl/tqftpserv* 2>/dev/null
echo "=== tqftpserv 路径翻译逻辑 ==="
grep -rn "firmware\|modem_pr\|/readonly\|image/" /home/yao14/gauguin/dl/tqftpserv-src/*.c 2>/dev/null | head -30
ls /home/yao14/gauguin/dl/tqftpserv-src/ 2>/dev/null
echo INSPECT_DONE
