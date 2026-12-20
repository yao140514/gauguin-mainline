#!/bin/sh
echo "=== uname ==="; uname -a; uptime
echo "=== services ==="; systemctl is-active ModemManager qmi-loc-gan
echo "=== cards ==="; cat /proc/asound/cards; aplay -l 2>&1 | head -20
echo "=== i2c devices ls ==="; ls -l /sys/bus/i2c/devices/ | grep -iE "i2c-7\b|i2c-7/|7-00" | head
echo "=== i2c 7-0040/41 ==="; ls -d /sys/bus/i2c/devices/7-00* 2>&1
echo "=== lsmod ==="; lsmod | grep -Ei "cs35l|snd_|wcd|q6|swr|soundwire" | head -40
echo "=== modules dir ==="; ls /lib/modules 2>&1
echo "=== dmesg cs35 ==="; dmesg | grep -Ei "cs35l|35l41" | head -30
echo "=== dmesg mi2s/i2s/lpass ==="; dmesg | grep -Ei "mi2s|lpass|va-macro|tx-macro|rx-macro|wsa|audio" | head -40
echo "=== aliases ==="; ls /proc/device-tree/aliases 2>/dev/null | tr '\n' ' '; echo
echo "=== model ==="; cat /proc/device-tree/model; echo
echo "=== cmdline ==="; cat /proc/cmdline
echo "=== gpio ==="; cat /sys/kernel/debug/gpio 2>/dev/null | grep -E "gpio-(47|12|48)\b" 
echo "=== i2cdetect? ==="; which i2cdetect i2cget 2>&1
echo "=== pinconf gpio47/12/48 ==="; for p in 47 12 48; do printf "pin%s=" $p; cat /sys/kernel/debug/pinctrl/*tlmm*/pinconf-pins 2>/dev/null | grep -E "pin $p " | head -1; echo; done
echo "=== sound card debugfs ==="; ls /sys/kernel/debug/asoc/ 2>&1 | head
echo "=== firmware dir ==="; ls /lib/firmware/ 2>&1 | head -20; ls /lib/firmware/qcom 2>&1 | head
echo "=== persist/firmware vendor files ==="; ls -la /vendor/firmware 2>&1 | grep -i cs35 | head; find / -maxdepth 3 -iname "*cs35l41*" 2>/dev/null | head
echo "=== done ==="
