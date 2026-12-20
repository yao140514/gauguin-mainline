#!/usr/bin/env python3
# 完整复刻 MM 的 LOC 初始化序列（指示均不连接=丢失），观察 start 是否 46
import sys
import gi
gi.require_version('Qmi', '1.0')
gi.require_version('Qrtr', '1.0')
from gi.repository import Qmi, GLib, Gio, Qrtr

MODE = sys.argv[1] if len(sys.argv) > 1 else 'lost'
loop = GLib.MainLoop()
state = {'step': 0}

def log(*a):
    print('[full %s]' % MODE, *a, flush=True)

def make_input(cls):
    try:
        return cls.new()
    except Exception:
        return cls()

def on_ind_types(c, out):
    log('ind get-nmea-types:', out.get_nmea_types())

def schedule_start(delay_ms=10200):
    GLib.timeout_add(delay_ms, lambda: (do_start(), False)[0])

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

def step_gnt(tag):
    c = state['client']
    def resp(obj, res, data):
        log('get_nmea_types RESP')
        try:
            c.get_nmea_types_finish(res)
        except Exception as e:
            log('  ERR', e); loop.quit(); return
        schedule_start()
    log('calling get_nmea_types')
    c.get_nmea_types(None, 10, None, resp, None)

def step_getserver():
    c = state['client']
    inp = make_input(Qmi.MessageLocGetServerInput)
    try:
        st = int(Qmi.LocServerType.UMTS_SLP)
    except Exception:
        st = 1
    try:
        at = int(Qmi.LocServerAddressType.IPV4) | int(Qmi.LocServerAddressType.URL)
    except Exception:
        at = 3
    try:
        inp.set_server_type(Qmi.LocServerType(st))
    except Exception as e:
        log('set_server_type err', e)
    try:
        inp.set_server_address_type(Qmi.LocServerAddressType(at))
    except Exception as e:
        log('set_server_address_type err', e)
    def resp(obj, res, data):
        log('get_server RESP')
        try:
            c.get_server_finish(res)
        except Exception as e:
            log('  ERR', e); loop.quit(); return
        GLib.timeout_add(10200, lambda: (step_gnt('after_server'), False)[0])
    log('calling get_server')
    c.get_server(inp, 10, None, resp, None)

def step_predorbits():
    c = state['client']
    def resp(obj, res, data):
        log('get_predicted_orbits RESP')
        try:
            c.get_predicted_orbits_data_source_finish(res)
        except Exception as e:
            log('  ERR', e); loop.quit(); return
        GLib.timeout_add(10200, lambda: (step_getserver(), False)[0])
    log('calling get_predicted_orbits_data_source')
    c.get_predicted_orbits_data_source(None, 10, None, resp, None)

def on_client(dev, res, data):
    try:
        client = dev.allocate_client_finish(res)
    except Exception as e:
        log('alloc ERR', e); loop.quit(); return
    state['client'] = client
    if MODE == 'consumed':
        h = client.connect('get-nmea-types', on_ind_types)
        log('connected get-nmea-types handler', h)
    step_predorbits()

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

GLib.timeout_add_seconds(80, lambda: (log('overall timeout'), loop.quit(), False)[0])
Qrtr.Bus.new(1000, None, on_bus, None)
loop.run()
