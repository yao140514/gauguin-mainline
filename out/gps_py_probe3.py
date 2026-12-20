#!/usr/bin/env python3
import gi
gi.require_version('Qmi', '1.0')
from gi.repository import Qmi, GLib, Gio, GObject

print("new_from_node:", Qmi.Device.new_from_node.__doc__)
print("new:", Qmi.Device.new.__doc__)
print("CID consts:", [x for x in dir(Qmi) if 'CID' in x])
print("NmeaType members:", [x for x in dir(Qmi.LocNmeaType) if not x.startswith('_')])
print("EventReg members:", [x for x in dir(Qmi.LocEventRegistrationFlag) if not x.startswith('_')])
print("OpMode members:", [x for x in dir(Qmi.LocOperationMode) if not x.startswith('_')])
print("DeviceOpenFlags:", [x for x in dir(Qmi.DeviceOpenFlags) if not x.startswith('_')])
print("ClientLoc signals:", GObject.signal_list_names(Qmi.ClientLoc))
print("done")
