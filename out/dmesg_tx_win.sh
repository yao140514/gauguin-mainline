#!/bin/sh
# 提取 /tmp/txfull.log 中 dmesg 部分 25~32 秒的日志
awk '/=== dmesg full ===/{f=1} f && /^\[/ { line=$0; sub(/^\[ */,"",line); t=line+0; if (t>=25 && t<=32) print $0 }' /tmp/txfull.log | head -150
