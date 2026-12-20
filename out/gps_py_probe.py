#!/usr/bin/env python3
import gi
gi.require_version('Qmi', '1.0')
from gi.repository import Qmi, GLib, Gio

print("=== Qmi.Device attrs ===")
print([m for m in dir(Qmi.Device) if not m.startswith('_')])
print("=== Qmi.Client attrs ===")
print([m for m in dir(Qmi.Client) if not m.startswith('_')])
print("=== ClientLoc.start doc ===")
print(Qmi.ClientLoc.start.__doc__)
print("=== ClientLoc.start_finish doc ===")
print(Qmi.ClientLoc.start_finish.__doc__)
print("=== ClientLoc.set_nmea_types doc ===")
print(Qmi.ClientLoc.set_nmea_types.__doc__)
print("=== ClientLoc.register_events doc ===")
print(Qmi.ClientLoc.register_events.__doc__)
print("=== LocNmeaType enum ===")
print(Qmi.LocNmeaType.__enum_values__)
print("=== LocOperationMode enum ===")
print(Qmi.LocOperationMode.__enum_values__)
print("=== Service enum LOC ===")
print(Qmi.Service.LOC)
print("done")
