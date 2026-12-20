#!/bin/bash
# 克隆 pd-mapper 源码（WSL 有外网）
cd /home/yao14/gauguin
if [ -d pd-mapper ]; then
  echo "pd-mapper 目录已存在"
else
  git clone --depth 1 https://github.com/linux-msm/pd-mapper.git 2>&1 | tail -2
fi
ls -la pd-mapper 2>&1 | head -20
echo "=== README 前 60 行 ==="
head -60 pd-mapper/README* 2>/dev/null
echo CLONE_DONE
