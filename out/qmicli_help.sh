#!/bin/sh
# 查看 qmicli UIM provisioning 选项语法（只读）
qmicli --help-all 2>&1 | grep -iE 'provision|session' | head -20
