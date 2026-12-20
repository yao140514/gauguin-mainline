#!/bin/bash
cd /home/yao14/gauguin/mm-src
echo "=== voice.json 540-660 行 ==="
sed -n '540,660p' qmi-service-voice.json
echo VOICE_JSON_CTX_DONE
