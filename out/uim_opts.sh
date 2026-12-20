#!/bin/sh
# 列出全部 uim 选项并尝试 SIM 上电
echo "=== uim options ==="
qmicli --help-all 2>&1 | grep -E '^\s+--uim-' | head -40
