#!/usr/bin/env python3
# 复刻 MM 流程：get_nmea_types -> (等/不等) -> start(session16 + MM TLVs)
# 用法: python3 gps_mm_mimic.py lost|consumed
import sys
import gi
gi.require_version('Qmi', '1.0')
gi.require_version('Qrtr', '1.0')
from gi.repository import Qmi, GLib, Gio, Qrtr

MODE = sys.argv[1] if len(sys.argv) > 1 else 'lost'
loop = GLib.MainLoop()
state = {}

def log(*a):
    print('[mimic %s]' % MODE, *a, flush=True)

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
    log('calling start (sid=16, mm tlvs)')
    def cb(obj, res, data):
        try:
            c.start_finish(res)
            log('START OK')
        except Exception as e:
            log('START ERR:', e)
        loop.quit()
    c.start(inp, 10, None, cb, None)

def on_gnt_ind(c, out):
    log('get-nmea-types indication ARRIVED (consumed)')
    try:
        log('  types:', out.get_nmea_types())
    except Exception as e:
        log('  types err', e)

def on_gnt_resp(c, res, data):
    log('get_nmea_types RESP')
    try:
        c.get_nmea_types_finish(res)
        log('  result ok')
    except Exception as e:
        log('  ERR', e); loop.quit(); return
    if MODE == 'lost':
        log('waiting 10.5s like MM timeout...')
        GLib.timeout_add(10500, lambda: (do_start(), False)[0])
    else:
        GLib.timeout_add(1000, lambda: (do_start(), False)[0])

def on_client(dev, res, data):
    try:
        client = dev.allocate_client_finish(res)
    except Exception as e:
        log('alloc ERR', e); loop.quit(); return
    state['client'] = client
    if MODE == 'consumed':
        h = client.connect('get-nmea-types', on_gnt_ind)
        log('connected get-nmea-types handler', h)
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

GLib.timeout_add_seconds(40, lambda: (log('overall timeout'), loop.quit(), False)[0])
Qrtr.Bus.new(1000, None, on_bus, None)
loop.run()
