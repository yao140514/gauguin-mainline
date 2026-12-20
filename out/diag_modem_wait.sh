echo "=== uptime"; cat /proc/uptime
echo "=== mmcli -L"; mmcli -L 2>&1
echo "=== MM journal last 25"; journalctl -u ModemManager --no-pager -n 25 2>&1 | tail -18
echo "=== svc"; for s in ModemManager modem-start rmtfs tqftpserv modem-data; do echo -n "$s="; systemctl is-active $s 2>&1; done
echo "=== dmesg modem"; dmesg | grep -iE 'modem|ipa|q6v5' | tail -8
echo "=== data svc log"; journalctl -u modem-data --no-pager -n 10 2>&1 | tail -8
