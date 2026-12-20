#!/bin/bash
cd /home/yao14/gauguin/mm-src
code=$(curl -sL --max-time 60 -o qmi-service-voice.json -w "%{http_code}" "https://sources.debian.org/data/main/libq/libqmi/1.36.0-1/data/qmi-service-voice.json")
echo "http=$code size=$(stat -c %s qmi-service-voice.json 2>/dev/null)"
echo "=== Dial Call 定义 ==="
python3 - <<'EOF'
import json
d = json.load(open('qmi-service-voice.json'))
for msg in d.get('messages', []):
    if 'Dial' in msg.get('name','') or 'dial' in msg.get('name','').lower():
        print(json.dumps(msg, indent=1)[:3000])
EOF
echo VOICE_JSON_DONE
