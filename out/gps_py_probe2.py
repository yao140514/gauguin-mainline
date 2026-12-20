#!/usr/bin/env python3
import gi
gi.require_version('Qmi', '1.0')
from gi.repository import Qmi, GLib, Gio

def show(name, obj):
    print("###", name)
    print(getattr(obj, '__doc__', obj))

show("Device.new_from_node", Qmi.Device.new_from_node)
show("Device.allocate_client", Qmi.Device.allocate_client)
show("Device.open", Qmi.Device.open)
show("LocNmeaType", Qmi.LocNmeaType.__flags_values__)
show("LocEventRegistrationFlag", Qmi.LocEventRegistrationFlag.__flags_values__)
show("LocOperationMode", Qmi.LocOperationMode.__enum_values__)
for cls, nm in [(Qmi.MessageLocStartInput, 'StartInput'),
                (Qmi.MessageLocSetNmeaTypesInput, 'SetNmeaTypesInput'),
                (Qmi.MessageLocRegisterEventsInput, 'RegisterEventsInput'),
                (Qmi.MessageLocSetOperationModeInput, 'SetOperationModeInput')]:
    print("### %s attrs:" % nm)
    print([m for m in dir(cls) if 'set_' in m or 'get_' in m])
    for m in dir(cls):
        if m in ('set_session_id','set_nmea_types','set_engine_state','set_event_registration_mask','set_operation_mode'):
            print('   ', m, getattr(cls, m).__doc__)
print("done")
