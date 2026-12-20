#!/usr/bin/env python3
# QMI LOC 单进程测试（实验用）：连接 QRTR node 0 的 LOC 服务，执行 set_nmea_types / register_events / start
import sys, time
import gi
gi.require_version('Qmi', '1.0')
from gi.repository import Qmi, GLib, Gio, GObject

loop = GLib.MainLoop()
state = {'client': None, 'dev': None, 'step': 0, 'pos': 0, 'nmea': 0, 'sv': 0}

def log(*a):
    print(*a, flush=True)

def stop_after(sec):
    GLib.timeout_add_seconds(sec, lambda: (log('== timeout reached, stopping =='), do_stop(), False)[0])

def make_input(cls):
    try:
        return cls.new()
    except Exception as e:
        log('new() failed for', cls, e, '-> try ctor')
        return cls()

def quit_loop(*a):
    loop.quit()

def do_stop():
    c = state['client']
    if not c:
        loop.quit(); return
    try:
        inp = make_input(Qmi.MessageLocStopInput)
        inp.set_session_id(0)
    except Exception as e:
        log('stop input err:', e); loop.quit(); return
    def on_stop(obj, res, data):
        try:
            out = c.stop_finish(res)
            log('stop_finish OK:', out)
        except Exception as e:
            log('stop_finish err:', e)
        loop.quit()
    c.stop(inp, 10, None, on_stop, None)

def dump_out(name, out):
    try:
        ms = [m for m in dir(out) if m.startswith('get_')]
        vals = {}
        for m in ms:
            try:
                v = getattr(out, m)()
                if isinstance(v, tuple) and len(v) == 2 and isinstance(v[0], bool):
                    v = v[1]
                vals[m[4:]] = v
            except Exception as e:
                pass
        log('OUT', name, vals)
    except Exception as e:
        log('OUT', name, 'dump err', e, repr(out))

def on_start(obj, res, data):
    c = state['client']
    try:
        out = c.start_finish(res)
        log('start_finish OK:', out)
        dump_out('start', out)
    except Exception as e:
        log('start_finish ERR:', e)
        log('--- will still wait 20s for any indications ---')
        return

def on_register(obj, res, data):
    c = state['client']
    try:
        out = c.register_events_finish(res)
        log('register_events_finish OK')
        dump_out('register', out)
    except Exception as e:
        log('register_events_finish ERR:', e)
        return
    log('== calling start ==')
    inp = make_input(Qmi.MessageLocStartInput)
    inp.set_session_id(0)
    try:
        inp.set_minimum_interval_between_position_reports(1000)
    except Exception as e:
        log('set min interval err:', e)
    c.start(inp, 20, None, on_start, None)

def on_nmea(obj, res):
    state['nmea'] += 1
    log('IND nmea #%d:' % state['nmea'], str(res)[:200])
    if state['nmea'] <= 3:
        try:
            log('  nmea str:', res.get_nmea())
        except Exception as e:
            log('  nmea get err', e)

def on_sv(obj, res):
    state['sv'] += 1
    log('IND sv #%d:' % state['sv'], str(res)[:200])
    if state['sv'] <= 1:
        dump_out('sv', res)

def on_pos(obj, res):
    state['pos'] += 1
    log('IND pos #%d:' % state['pos'], str(res)[:200])
    if state['pos'] <= 3:
        dump_out('pos', res)

def on_engine(obj, res):
    log('IND engine-state:', str(res)[:300])

def on_fix(obj, res):
    log('IND fix-session-state:', str(res)[:300])

def on_ready(obj, res, data):
    c = state['client']
    try:
        out = c.set_nmea_types_finish(res)
        log('set_nmea_types_finish OK')
        dump_out('nmea_types', out)
    except Exception as e:
        log('set_nmea_types_finish ERR:', e)
    log('== calling register_events ==')
    inp2 = make_input(Qmi.MessageLocRegisterEventsInput)
    mask = (int(Qmi.LocEventRegistrationFlag.POSITION_REPORT) |
            int(Qmi.LocEventRegistrationFlag.GNSS_SATELLITE_INFO) |
            int(Qmi.LocEventRegistrationFlag.NMEA) |
            int(Qmi.LocEventRegistrationFlag.ENGINE_STATE) |
            int(Qmi.LocEventRegistrationFlag.FIX_SESSION_STATE))
    try:
        inp2.set_event_registration_mask(Qmi.LocEventRegistrationFlag(mask))
    except Exception as e:
        log('set mask err:', e, 'mask=', mask); loop.quit(); return
    c.register_events(inp2, 15, None, on_register, None)

def on_client(dev, res, data):
    try:
        client = dev.allocate_client_finish(res)
    except Exception as e:
        log('allocate_client ERR:', e); loop.quit(); return
    state['client'] = client
    log('client created:', type(client))
    log('client is ClientLoc?', isinstance(client, Qmi.ClientLoc))
    for sig, cb in [('position-report', on_pos), ('gnss-sv-info', on_sv), ('nmea', on_nmea),
                    ('engine-state', on_engine), ('fix-session-state', on_fix)]:
        try:
            h = client.connect(sig, cb)
            log('connected', sig, 'handler', h)
        except Exception as e:
            log('connect', sig, 'ERR:', e)
    log('== calling set_nmea_types ==')
    inp = make_input(Qmi.MessageLocSetNmeaTypesInput)
    mask = (int(Qmi.LocNmeaType.GGA) | int(Qmi.LocNmeaType.GSA) | int(Qmi.LocNmeaType.GSV) |
            int(Qmi.LocNmeaType.RMC) | int(Qmi.LocNmeaType.VTG))
    log('nmea mask int:', mask)
    inp.set_nmea_types(Qmi.LocNmeaType(mask))
    client.set_nmea_types(inp, 15, None, on_ready, None)

def on_open(dev, res, data):
    try:
        ok = dev.open_finish(res)
    except Exception as e:
        log('open_finish ERR:', e); loop.quit(); return
    log('device open OK')
    dev.allocate_client(Qmi.Service.LOC, Qmi.CID_NONE, 20, None, on_client, None)

def on_new_dev(src, res, data):
    try:
        dev = Qmi.Device.new_from_node_finish(res)
    except Exception as e:
        log('new_from_node_finish ERR:', e); loop.quit(); return
    state['dev'] = dev
    log('device created')
    dev.open(Qmi.DeviceOpenFlags.NONE, 10, None, on_open, None)

log('new_from_node doc:', Qmi.Device.new_from_node.__doc__)
gi.require_version('Qrtr', '1.0')
from gi.repository import Qrtr

def on_bus(src, res, data):
    try:
        bus = Qrtr.Bus.new_finish(res)
    except Exception as e:
        log('bus new_finish ERR:', e); loop.quit(); return
    state['bus'] = bus
    node = bus.get_node(0)
    log('qrtr node:', node, 'id=', node.get_id() if node else None)
    if node is None:
        log('no qrtr node 0'); loop.quit(); return
    Qmi.Device.new_from_node(node, None, on_new_dev, None)

Qrtr.Bus.new(2000, None, on_bus, None)

GLib.timeout_add_seconds(150, lambda: (log('== overall timeout, stopping =='), do_stop(), False)[0])
loop.run()
log('EXIT pos=%d nmea=%d sv=%d' % (state['pos'], state['nmea'], state['sv']))
