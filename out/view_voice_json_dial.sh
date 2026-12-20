#!/bin/bash
cd /home/yao14/gauguin/mm-src
head -20 qmi-service-voice.json
echo "=== Dial 相关行号 ==="
grep -n "Dial" qmi-service-voice.json | head -10
echo "=== Dial Call 定义段 ==="
L=$(grep -n '"Dial Call"' qmi-service-voice.json | head -1 | cut -d: -f1)
echo "line=$L"
if [ -n "$L" ]; then sed -n "$((L-2)),$((L+120))p" qmi-service-voice.json; fi
echo VIEW_VOICE_JSON_DONE
