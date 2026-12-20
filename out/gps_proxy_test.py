#!/usr/bin/env python3
# 测试 proxy 模式对 LOC start 的影响
# 用法: python3 gps_proxy_test.py proxy|direct
import sys
import gi
gi.require_version('Qmi', '1.0')
gi.require_version('Qrtr', '1.0')
from gi.repository import Qmi, GLib, Gio, Qrtr

MODE = sys.argv[1] if len(sys.argv) > 1 else 'proxy'
loop = GLib.MainLoop()
state = {}

def log(*a):
    print('[proxy-test %s]' % MODE, *a, flush=True)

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

def on_gnt_resp(c, res, data):
    log('get_nmea_types RESP')
    try:
        c.get_nmea_types_finish(res)
        log('  result ok')
    except Exception as e:
        log('  ERR', e); loop.quit(); return
    GLib.timeout_add(10500, lambda: (do_start(), False)[0])

def on_client(dev, res, data):
    try:
        client = dev.allocate_client_finish(res)
    except Exception as e:
        log('alloc ERR', e); loop.quit(); return
    state['client'] = client
    client.get_nmea_types(None, 10, None, on_gnt_resp, None)

def on_open(dev, res, data):
    try:
        dev.open_finish(res)
        log('device open OK')
    except Exception as e:
        log('open ERR', e); loop.quit(); return
    dev.allocate_client(Qmi.Service.LOC, Qmi.CID_NONE, 10, None, on_client, None)

def on_dev(src, res, data):
    try:
        dev = Qmi.Device.new_from_node_finish(res)
    except Exception as e:
        log('dev ERR', e); loop.quit(); return
    state['dev'] = dev
    flags = Qmi.DeviceOpenFlags.PROXY if MODE == 'proxy' else Qmi.DeviceOpenFlags.NONE
    log('opening with flags:', flags)
    dev.open(flags, 10, None, on_open, None)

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
