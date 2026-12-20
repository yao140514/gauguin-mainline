#!/bin/sh
# 检查 QRTR / ModemManager / rmnet 现状（只读）
echo "=== qrtr dmesg ==="
dmesg | grep -iE 'qrtr|smd|glink-edge.IPCRTR' | head -20
echo "=== rpmsg IPCRTR devices ==="
ls /sys/bus/rpmsg/devices/ | grep -iE 'IPCRTR|DATA'
echo "=== qrtr cmdline tools ==="
for t in qrtr-lookup qrtr-ns qmicli qmi-network mmcli wwan; do command -v $t 2>/dev/null || echo "missing: $t"; done
echo "=== ModemManager ==="
mmcli -L 2>&1 | head -10
systemctl status ModemManager 2>&1 | head -8
journalctl -u ModemManager --no-pager -n 15 2>&1 | tail -15
echo "=== net ==="
ip -br link | head -15
ip -br addr show rmnet_ipa0 2>&1
echo "=== wwan class ==="
ls /sys/class/wwan/ 2>/dev/null || echo no-wwan
echo "=== libqrtr ==="
ls /usr/lib/aarch64-linux-gnu/libqrtr* /usr/lib/aarch64-linux-gnu/libqmi* 2>/dev/null | head
