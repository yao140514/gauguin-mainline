echo "=== MM journal tail"
journalctl -u ModemManager --no-pager -n 30 2>&1 | tail -20
echo "=== net"
ls /sys/class/net
echo "=== ipa"
ls /sys/bus/platform/devices/1e40000.ipa 2>&1 | head -5
ls -la /dev/ipa 2>&1
echo "=== mmcli -L"
mmcli -L 2>&1
echo "=== qrtr"
ls /sys/class/qrtr* 2>/dev/null | head
echo "=== ipa debug"
ls /sys/kernel/debug/ipa 2>/dev/null | head -5
echo "=== dmesg tail"
dmesg | tail -5
