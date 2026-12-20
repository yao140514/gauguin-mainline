#!/usr/bin/env python3
import gi
gi.require_version('Qmi', '1.0')
from gi.repository import Qmi
for m in ['GGA','GSA','GSV','RMC','VTG','PQXFI','PSTIS','ALL']:
    try:
        v = getattr(Qmi.LocNmeaType, m)
        print(m, '=', int(v), hex(int(v)))
    except Exception as e:
        print(m, 'err', e)
print("value_nicks:", Qmi.LocNmeaType.value_nicks)
print("value_names:", Qmi.LocNmeaType.value_names)
