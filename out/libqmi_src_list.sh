#!/bin/bash
echo "=== libqmi src 下 voice 相关 ==="
curl -sL --max-time 30 "https://sources.debian.org/api/src/libqmi/1.36.0-1/src/" | tr ',' '\n' | grep -iE '"name".*voice' | head -10
echo LIST3_DONE
