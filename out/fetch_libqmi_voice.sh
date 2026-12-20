#!/bin/bash
cd /home/yao14/gauguin/mm-src
echo "=== libqmi 版本列表 ==="
curl -sL --max-time 30 "https://sources.debian.org/api/src/libqmi/" | head -c 1200
echo
echo "=== MM 里 voice domain/config 相关 ==="
grep -in "voice_domain\|voice_config\|VoiceDomain\|voice-domain" mm-broadband-modem-qmi.c | head -20
echo LIBQMI_LIST_DONE
