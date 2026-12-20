#!/bin/bash
echo "=== libqmi 1.36.0-1 顶层 ==="
curl -sL --max-time 30 "https://sources.debian.org/api/src/libqmi/1.36.0-1/" | tr ',' '\n' | grep -E '"name"' | head -30
echo "=== libqmi-glib 下 voice 文件 ==="
curl -sL --max-time 30 "https://sources.debian.org/api/src/libqmi/1.36.0-1/libqmi-glib/" | tr ',' '\n' | grep -iE '"name".*(voice|enums)' | head -10
echo LIBQMI_LIST2_DONE
