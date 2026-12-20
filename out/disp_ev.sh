#!/bin/sh
echo "=== events (panel/dsi/kept) ==="
dmesg | grep -E 'panel-nt36672c|msm_dsi|kept on|dsi' | tail -40
echo "=== first dpu error time ==="
dmesg | grep -E 'dpu error' | head -2
echo "=== count dpu errors ==="
dmesg | grep -c 'dpu error'
echo "=== wled/backlight ==="
dmesg | grep -iE 'wled|backlight|pwm' | tail -20
echo "=== phoc/power mgmt ==="
dmesg | grep -iE 'pm-suspend|suspend|resume|idle' | tail -20
