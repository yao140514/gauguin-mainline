#!/bin/sh
echo "=== uname ==="; uname -a; uptime
echo "=== kallsyms voice ==="
grep -icE 'q6voice|voc_|msm_pcm_voice|msm_pcm_host_voice|q6cvp|q6cvs|voice_mhi' /proc/kallsyms
echo "=== apr services in dmesg ==="
dmesg | grep -iE 'Adding APR/GPR dev|apr_audio_svc' | tail -20
echo "=== sound devices ==="
cat /proc/asound/devices 2>&1 | head -30
echo "=== pcm list ==="
cat /proc/asound/card0/pcm0p/info 2>&1 | head -12
cat /proc/asound/pcm 2>&1
echo "=== modem voice ==="
mmcli -m 0 2>&1 | sed -n '35,120p'
echo "--- voice-status ---"
mmcli -m 0 --voice-status 2>&1 | head -20
echo "=== asoc components ==="
ls "/sys/kernel/debug/asoc/Xiaomi Redmi Note 9 Pro 5G/" 2>&1
