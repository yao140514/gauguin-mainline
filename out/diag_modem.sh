echo "=== mmcli -m 0"
mmcli -m 0 2>&1 | sed -n '1,70p'
echo "=== sim"
mmcli -m 0 --sim 2>&1 | head -30
echo "=== journal ModemManager"
journalctl -u ModemManager --no-pager -n 80 2>&1 | grep -iE 'error|fail|warn|modem|ready|pin|sim|disable|enable|provision|timeout' | tail -30
echo "=== dmesg modem/ipa"
dmesg | grep -iE 'ipa|rmnet|mhi|modem|q6v5|mdt|subsys|mba' | tail -20
echo "=== net"
ls /sys/class/net
echo "=== services"
for s in ModemManager modem-start rmtfs tqftpserv; do echo -n "$s="; systemctl is-active $s 2>&1; done
echo "=== modem-start unit"
systemctl cat modem-start.service 2>&1 | head -25
echo "=== fs mcfg"
ls -la /vendor/firmware_mnt /firmware_mnt /vendor 2>/dev/null | head
