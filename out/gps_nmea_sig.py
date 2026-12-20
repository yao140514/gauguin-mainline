#!/usr/bin/env python3
# 测试 get-nmea-types 指示到达时机：python3 gps_nmea_sig.py before|after
import sys
import gi
gi.require_version('Qmi', '1.0')
gi.require_version('Qrtr', '1.0')
from gi.repository import Qmi, GLib, Gio, Qrtr

MODE = sys.argv[1] if len(sys.argv) > 1 else 'after'
loop = GLib.MainLoop()
state = {'client': None}

def log(*a):
    print('[%s]' % MODE, *a, flush=True)

def on_ind(c, out):
    log('IND get-nmea-types ARRIVED')
    try:
        log('  status:', out.get_indication_status())
    except Exception as e:
        log('  status err', e)
    try:
        log('  types:', out.get_nmea_types())
    except Exception as e:
        log('  types err', e)
    loop.quit()

def on_resp(c, res, data):
    log('RESP get_nmea_types')
    try:
        out = c.get_nmea_types_finish(res)
        log('  result:', out)
    except Exception as e:
        log('  RESP ERR:', e); loop.quit(); return
    if MODE == 'after':
        h = c.connect('get-nmea-types', on_ind)
        log('  connected handler AFTER resp, id=', h)
    GLib.timeout_add_seconds(12, lambda: (log('TIMEOUT no indication'), loop.quit(), False)[0])

def on_client(dev, res, data):
    try:
        client = dev.allocate_client_finish(res)
    except Exception as e:
        log('alloc ERR', e); loop.quit(); return
    state['client'] = client
    if MODE == 'before':
        try:
            h = client.connect('get-nmea-types', on_ind)
            log('connected handler BEFORE req, id=', h)
        except Exception as e:
            log('connect err', e)
    log('calling get_nmea_types, doc:', Qmi.ClientLoc.get_nmea_types.__doc__)
    try:
        client.get_nmea_types(None, 10, None, on_resp, None)
    except Exception as e:
        log('call err', e); loop.quit()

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
    dev.open(Qmi.DeviceOpenFlags.NONE, 10, None, on_open, None)

def on_bus(src, res, data):
    try:
        bus = Qrtr.Bus.new_finish(res)
    except Exception as e:
        log('bus ERR', e); loop.quit(); return
    node = bus.get_node(0)
    Qmi.Device.new_from_node(node, None, on_dev, None)

GLib.timeout_add_seconds(25, lambda: (log('overall timeout'), loop.quit(), False)[0])
Qrtr.Bus.new(1000, None, on_bus, None)
loop.run()
