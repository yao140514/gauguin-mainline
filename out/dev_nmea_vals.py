#!/usr/bin/env python3
import gi
gi.require_version('Qmi', '1.0')
from gi.repository import Qmi
for m in ['GGA','GSA','GSV','RMC','VTG','PQXFI','PSTIS','ALL']:
    v = getattr(Qmi.LocNmeaType, m)
    print(m, 'int=', int(v), 'hex=', hex(int(v)))
