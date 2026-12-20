#!/usr/bin/env python3
# 测试：响应后立即发 start 是否触发 46
# 用法: python3 gps_instant_test.py instant|set_instant|delayed
import sys
import gi
gi.require_version('Qmi', '1.0')
gi.require_version('Qrtr', '1.0')
from gi.repository import Qmi, GLib, Gio, Qrtr

MODE = sys.argv[1] if len(sys.argv) > 1 else 'instant'
loop = GLib.MainLoop()
state = {}

def log(*a):
    print('[inst %s]' % MODE, *a, flush=True)

def make_input(cls):
    try:
        return cls.new()
    except Exception:
        return cls()

def do_start():
    c = state['client']
    inp = make_input(Qmi.MessageLocStartInput)
    inp.set_session_id(16)
    inp.set_minimum_interval_between_position_reports(1000)
    inp.set_intermediate_report_state(Qmi.LocIntermediateReportState(2))
    inp.set_fix_recurrence_type(Qmi.LocFixRecurrenceType(1))
    log('calling start')
    def cb(obj, res, data):
        try:
            c.start_finish(res)
            log('START OK')
        except Exception as e:
            log('START ERR:', e)
        loop.quit()
    c.start(inp, 10, None, cb, None)

def after_resp(tag):
    if MODE == 'delayed':
        GLib.timeout_add(1500, lambda: (do_start(), False)[0])
    else:
        do_start()

def on_set_resp(c, res, data):
    log('set_nmea_types RESP')
    try:
        c.set_nmea_types_finish(res)
    except Exception as e:
        log('  ERR', e); loop.quit(); return
    after_resp('set')

def on_gnt_resp(c, res, data):
    log('get_nmea_types RESP')
    try:
        c.get_nmea_types_finish(res)
    except Exception as e:
        log('  ERR', e); loop.quit(); return
    after_resp('get')

def on_client(dev, res, data):
    try:
        client = dev.allocate_client_finish(res)
    except Exception as e:
        log('alloc ERR', e); loop.quit(); return
    state['client'] = client
    if MODE == 'set_instant':
        inp = make_input(Qmi.MessageLocSetNmeaTypesInput)
        mask = (int(Qmi.LocNmeaType.GGA) | int(Qmi.LocNmeaType.GSA) | int(Qmi.LocNmeaType.GSV) |
                int(Qmi.LocNmeaType.RMC) | int(Qmi.LocNmeaType.VTG))
        inp.set_nmea_types(Qmi.LocNmeaType(mask))
        log('calling set_nmea_types')
        client.set_nmea_types(inp, 10, None, on_set_resp, None)
    else:
        log('calling get_nmea_types')
        client.get_nmea_types(None, 10, None, on_gnt_resp, None)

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
    state['bus'] = bus
    node = bus.get_node(0)
    state['node'] = node
    Qmi.Device.new_from_node(node, None, on_dev, None)

GLib.timeout_add_seconds(30, lambda: (log('overall timeout'), loop.quit(), False)[0])
Qrtr.Bus.new(1000, None, on_bus, None)
loop.run()
