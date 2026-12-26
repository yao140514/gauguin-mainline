#!/bin/sh
echo "=== 1) fix wdt-feed ==="
cat > /etc/systemd/system/wdt-feed.service <<'EOS'
[Unit]
Description=Hardware watchdog feeder
[Service]
ExecStart=/bin/sh -c 'exec 3>/dev/watchdog; while true; do echo 1 >&3; sleep 2; done'
Restart=always

[Install]
WantedBy=multi-user.target
EOS
systemctl daemon-reload
systemctl restart wdt-feed.service
grep ExecStart /etc/systemd/system/wdt-feed.service
echo "=== 2) restore passwords & sshd ==="
echo 'root:140514' | chpasswd && echo root_pw_ok
echo 'gauguin:140514' | chpasswd && echo gauguin_pw_ok
sed -i 's/^PermitEmptyPasswords yes/PermitEmptyPasswords no/' /etc/ssh/sshd_config
grep -i '^PermitEmptyPasswords' /etc/ssh/sshd_config
systemctl reload ssh 2>/dev/null || systemctl reload sshd 2>/dev/null
echo "=== 3) static IP 192.168.0.56 via netplan ==="
cp -a /etc/netplan/90-NM-0f68e700-3dcb-450f-87e5-570e17c5536f.yaml /tmp/np.bak.yaml
python3 - <<'EOF'
import yaml
p='/etc/netplan/90-NM-0f68e700-3dcb-450f-87e5-570e17c5536f.yaml'
d=yaml.safe_load(open(p))
w=list(d['network']['wifis'].values())[0]
w['dhcp4']=False
w['dhcp6']=False
w['addresses']=['192.168.0.56/24']
w['routes']=[{'to':'default','via':'192.168.0.1'}]
w['nameservers']={'addresses':['192.168.0.1']}
open(p,'w').write(yaml.safe_dump(d, default_flow_style=False, allow_unicode=True))
print("yaml_updated")
EOF
chmod 600 /etc/netplan/90-NM-0f68e700-3dcb-450f-87e5-570e17c5536f.yaml
echo "--- new yaml (tail) ---"
tail -22 /etc/netplan/90-NM-0f68e700-3dcb-450f-87e5-570e17c5536f.yaml
(sleep 1; netplan apply > /tmp/np_apply.log 2>&1; echo "np_rc=$?" >> /tmp/np_apply.log) &
echo DO_RECOVER_SCHEDULED
