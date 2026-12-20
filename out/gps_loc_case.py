#!/usr/bin/env python3
# QMI LOC 参数化用例：python3 gps_loc_case.py <nmea|--> <events|--> <start:default|mm|qmicli>
import sys, time
import gi
gi.require_version('Qmi', '1.0')
gi.require_version('Qrtr', '1.0')
from gi.repository import Qmi, GLib, Gio, Qrtr

CASE = sys.argv[1:]  # e.g. ['nmea', 'events', 'mm']
NEED_NMEA = 'nmea' in CASE
NEED_EVENTS = 'events' in CASE
START_MODE = 'default'
for c in CASE:
    if c in ('default', 'mm', 'qmicli', 'periodic', 'intermediate', 'minint'):
        START_MODE = c

loop = GLib.MainLoop()
state = {'dev': None, 'client': None}

def log(*a):
    print('[case %s]' % ' '.join(CASE), *a, flush=True)

def make_input(cls):
    try:
        return cls.new()
    except Exception:
        return cls()

def quit_after(sec):
    GLib.timeout_add_seconds(sec, lambda: (log('timeout quit'), loop.quit(), False)[0])

def restart_timeout(sec):
    GLib.timeout_add_seconds(sec, lambda: (log('overall timeout quit'), loop.quit(), False)[0])

def do_stop():
    c = state['client']
    try:
        inp = make_input(Qmi.MessageLocStopInput)
        inp.set_session_id(0)
    except Exception as e:
        log('stop input err', e); loop.quit(); return
    def cb(obj, res, data):
        try:
            c.stop_finish(res)
            log('stop OK')
        except Exception as e:
            log('stop ERR', e)
        loop.quit()
    c.stop(inp, 10, None, cb, None)

def on_start(obj, res, data):
    c = state['client']
    try:
        out = c.start_finish(res)
        log('START OK mode=%s' % START_MODE)
    except Exception as e:
        log('START ERR mode=%s: %s' % (START_MODE, e))
        loop.quit(); return
    GLib.timeout_add_seconds(3, lambda: (do_stop(), False)[0])

def do_start():
    c = state['client']
    inp = make_input(Qmi.MessageLocStartInput)
    inp.set_session_id(16 if 'sid16' in CASE else 0)
    if START_MODE == 'mm':
        # 复刻 MM: intermediate DISABLE(2), min 1000, PERIODIC(1)
        inp.set_intermediate_report_state(Qmi.LocIntermediateReportState(2))
        inp.set_minimum_interval_between_position_reports(1000)
        inp.set_fix_recurrence_type(Qmi.LocFixRecurrenceType(1))
    elif START_MODE == 'qmicli':
        inp.set_intermediate_report_state(Qmi.LocIntermediateReportState(1))
        inp.set_minimum_interval_between_position_reports(1000)
        inp.set_fix_recurrence_type(Qmi.LocFixRecurrenceType(1))
    elif START_MODE == 'periodic':
        inp.set_minimum_interval_between_position_reports(1000)
        inp.set_fix_recurrence_type(Qmi.LocFixRecurrenceType(1))
    elif START_MODE == 'intermediate':
        inp.set_intermediate_report_state(Qmi.LocIntermediateReportState(1))
        inp.set_minimum_interval_between_position_reports(1000)
    elif START_MODE == 'minint':
        inp.set_minimum_interval_between_position_reports(1000)
    # default: only session_id
    log('calling start mode=%s' % START_MODE)
    c.start(inp, 10, None, on_start, None)

def on_events_done():
    log('events OK')
    do_start()

def do_events():
    c = state['client']
    inp = make_input(Qmi.MessageLocRegisterEventsInput)
    mask = (int(Qmi.LocEventRegistrationFlag.POSITION_REPORT) |
            int(Qmi.LocEventRegistrationFlag.GNSS_SATELLITE_INFO) |
            int(Qmi.LocEventRegistrationFlag.NMEA) |
            int(Qmi.LocEventRegistrationFlag.ENGINE_STATE))
    inp.set_event_registration_mask(Qmi.LocEventRegistrationFlag(mask))
    def cb(obj, res, data):
        try:
            c.register_events_finish(res)
            log('events OK')
        except Exception as e:
            log('events ERR', e)
        do_start()
    c.register_events(inp, 10, None, cb, None)

def on_nmea_done():
    log('nmea OK')
    if NEED_EVENTS:
        do_events()
    else:
        do_start()

def do_nmea():
    c = state['client']
    inp = make_input(Qmi.MessageLocSetNmeaTypesInput)
    mask = (int(Qmi.LocNmeaType.GGA) | int(Qmi.LocNmeaType.GSA) | int(Qmi.LocNmeaType.GSV) |
            int(Qmi.LocNmeaType.RMC) | int(Qmi.LocNmeaType.VTG))
    inp.set_nmea_types(Qmi.LocNmeaType(mask))
    def cb(obj, res, data):
        try:
            c.set_nmea_types_finish(res)
            log('nmea OK')
        except Exception as e:
            log('nmea ERR', e)
        if NEED_EVENTS:
            do_events()
        else:
            do_start()
    c.set_nmea_types(inp, 10, None, cb, None)

def on_client(dev, res, data):
    try:
        client = dev.allocate_client_finish(res)
    except Exception as e:
        log('alloc ERR', e); loop.quit(); return
    state['client'] = client
    if NEED_NMEA:
        do_nmea()
    elif NEED_EVENTS:
        do_events()
    else:
        do_start()

def on_open(dev, res, data):
    try:
        dev.open_finish(res)
    except Exception as e:
        log('open ERR', e); loop.quit(); return
    dev.allocate_client(Qmi.Service.LOC, Qmi.CID_NONE, 10, None, on_client, None)

def on_dev(src, res, data):
    try:
        dev = Qmi.Device.new_from_node_finish(res)
    except Exception as e:
        log('dev ERR', e); loop.quit(); return
    state['dev'] = dev
    dev.open(Qmi.DeviceOpenFlags.NONE, 10, None, on_open, None)

def on_bus(src, res, data):
    try:
        bus = Qrtr.Bus.new_finish(res)
    except Exception as e:
        log('bus ERR', e); loop.quit(); return
    node = bus.get_node(0)
    Qmi.Device.new_from_node(node, None, on_dev, None)

log('fix_recurrence enum:', Qmi.LocFixRecurrenceType.__enum_values__)
log('intermediate enum:', Qmi.LocIntermediateReportState.__enum_values__)
restart_timeout(30)
Qrtr.Bus.new(1000, None, on_bus, None)
loop.run()

