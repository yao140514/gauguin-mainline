import hashlib, base64

pw = b'18607310396'
ssid = b'ChinaNet-Yao'
psk = hashlib.pbkdf2_hmac('sha1', pw, ssid, 4096, 32).hex()

wpa = f'''ctrl_interface=/run/wpa_supplicant
update_config=1
network={{
\tssid="ChinaNet-Yao"
\tpsk={psk}
\tscan_ssid=1
\tkey_mgmt=WPA-PSK
}}
'''.encode()

net = '''[Match]
Name=wlan0
[Network]
Address=192.168.0.56/24
Gateway=192.168.0.1
DNS=192.168.0.1
DNS=223.5.5.5
'''.encode()

print('WPA_B64=' + base64.b64encode(wpa).decode())
print('NET_B64=' + base64.b64encode(net).decode())
