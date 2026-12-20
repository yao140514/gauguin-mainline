#!/bin/sh
# GPS 探测 8：libqmi GI LOC 能力 & modem 固件 GNSS 字符串
echo "=== libqmi include dir ==="
ls /usr/include/libqmi-glib/ 2>/dev/null | head -10
ls /usr/include/libqmi-glib/generated/ 2>/dev/null | grep -i loc
echo "=== protocol error 46 ==="
python3 - <<'EOF'
import gi
gi.require_version('Qmi','1.0')
from gi.repository import Qmi
pe = None
for n in dir(Qmi):
    if 'ProtocolError' in n:
        pe = getattr(Qmi, n)
        print(n, 'found'); break
if pe is not None:
    vals = pe.__enum_values__
    for k,v in vals.items():
        if k in (44,45,46,47) or 'GENERAL' in str(v).upper():
            print(k, v)
print('--- nmea enums ---')
for n in dir(Qmi):
    if 'Nmea' in n or 'Loc' in n and 'enum' not in n.lower() and 'Status' not in n and 'Client' not in n:
        print(n)
EOF
echo "=== ClientLoc methods ==="
python3 - <<'EOF'
import gi
gi.require_version('Qmi','1.0')
from gi.repository import Qmi
ms = [m for m in dir(Qmi.ClientLoc) if not m.startswith('_')]
print(len(ms))
print(' '.join(ms))
EOF
echo "=== gnss strings in modem big bins ==="
for f in /lib/firmware/qcom/modem.b10 /lib/firmware/qcom/modem.b22 /lib/firmware/qcom/modem.b23 /lib/firmware/qcom/modem.b26; do
  [ -f "$f" ] && echo "$f $(stat -c%s $f): gnss=$(grep -a -i -c gnss $f) qmiLoc=$(grep -a -c QMI_LOC $f)"
done
echo "=== modem fw source? ==="
ls -l /lib/firmware/qcom/modem.* | head -5
md5sum /lib/firmware/qcom/modem.mdt /lib/firmware/qcom/modem.b26 2>/dev/null
echo "=== DONE ==="
