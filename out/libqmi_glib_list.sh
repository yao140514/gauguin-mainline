#!/bin/bash
echo "=== libqmi-glib 下 voice 文件 ==="
curl -sL --max-time 30 "https://sources.debian.org/api/src/libqmi/1.36.0-1/src/libqmi-glib/" | tr ',' '\n' | grep '"name"' | grep -iE "voice" | head -20
echo LIST5_DONE
