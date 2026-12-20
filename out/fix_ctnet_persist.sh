C=$(ls /run/NetworkManager/system-connections/netplan-NM-*.nmconnection 2>/dev/null | head -1)
echo "SRC=$C"
if [ -n "$C" ]; then
  cp "$C" /etc/NetworkManager/system-connections/ctnet.nmconnection
  chmod 600 /etc/NetworkManager/system-connections/ctnet.nmconnection
  echo "=== content ==="
  cat /etc/NetworkManager/system-connections/ctnet.nmconnection
  rm -f "$C"
fi
nmcli con reload 2>&1 | tail -2
sleep 2
echo "=== active connections ==="
nmcli -t -f NAME,UUID,DEVICE,STATE con show --active 2>&1 | head -6
echo "=== device ==="
nmcli -t -f DEVICE,TYPE,STATE,CONNECTION device status 2>&1 | head -8
