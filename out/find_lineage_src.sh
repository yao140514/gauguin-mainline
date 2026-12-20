#!/bin/bash
# 找 lineage24 源码 zip 并列出其中 qmi 相关文件
ls -la /home/yao14/gauguin/tmp/ 2>/dev/null | head -30
find /home/yao14/gauguin -maxdepth 3 -name "*.zip" 2>/dev/null | head -10
echo LIST_DONE
