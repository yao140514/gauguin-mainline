#!/usr/bin/env python3
# qmi-loc-gan.py — 小米 Redmi Note 9 Pro 5G (gauguin/SM7225) 主线 GNSS 守护进程
# 通过 QRTR 直接访问 modem(MPSS) 的 QMI LOC 服务（独立于 ModemManager）；
# 启动 GNSS 引擎并持续把定位结果写 /run/qmi-loc/fix.json，把 NMEA 追加写 /run/qmi-loc/nmea.txt。
import os, sys, json, time, signal
import gi
gi.require_version('Qmi', '1.0')
gi.require_version('Qrtr', '1.0')
from gi.repository import Qmi, GLib, Qrtr

RUNDIR = os.environ.get('QMI_LOC_RUNDIR', '/run/qmi-loc')
FIX_PATH = os.path.join(RUNDIR, 'fix.json')
NMEA_PATH = os.path.join(RUNDIR, 'nmea.txt')
NMEA_MAX = 64 * 1024
SESSION_ID = 0

loop = GLib.MainLoop()
S = {
    'bus': None, 'node': None, 'dev': None, 'client': None,
    'started': False, 'retry_id': 0, 'health_id': 0,
    'closing': False, 'sv_seen': False,
}

def log(*a):
    print('[qmi-loc-gan]', *a, flush=True)

def make_input(cls):
    try:
        return cls.new()
    except Exception:
        return cls()

def emit_json(obj):
    try:
        os.makedirs(RUNDIR, exist_ok=True)
        tmp = FIX_PATH + '.tmp'
        with open(tmp, 'w') as f:
            json.dump(obj, f)
        os.replace(tmp, FIX_PATH)
    except Exception as e:
        log('emit_json err', e)

def cancel(k):
    if S[k]:
        try:
            GLib.source_remove(S[k])
        except Exception:
            pass
        S[k] = 0

def teardown(reason):
    log('teardown:', reason)
    cancel('health_id')
    S['started'] = False
    c = S['client']
    S['client'] = None
    if c is not None:
        try:
            if c.is_valid():
                inp = make_input(Qmi.MessageLocStopInput)
                inp.set_session_id(SESSION_ID)
                c.stop(inp, 2, None, lambda *a: None, None)
        except Exception:
            pass
    S['dev'] = None
    S['node'] = None
    S['bus'] = None

def schedule_retry(delay_ms=4000):
    if S['closing'] or S['retry_id']:
        return
    S['retry_id'] = GLib.timeout_add(delay_ms, lambda: (S.__setitem__('retry_id', 0), connect_bus(), False)[2])

def fail(reason):
    log('FAIL:', reason)
    teardown(reason)
    schedule_retry()

def getv(out, meth):
    try:
        return getattr(out, meth)()
    except Exception:
        return None

# ---------------- indications ----------------
def on_position(client, out):
    sess = getv(out, 'get_session_status')
    st = None
    try:
        st = int(sess)
    except Exception:
        pass
    lat = getv(out, 'get_latitude')
    lon = getv(out, 'get_longitude')
    now = time.time()
    fix = {
        'ts': now,
        'session_id': getv(out, 'get_session_id'),
        'session_status': st,
        'valid': bool(st == 0 and lat is not None and lon is not None and (lat != 0 or lon != 0)),
        'latitude': lat,
        'longitude': lon,
        'altitude': getv(out, 'get_altitude'),
        'speed': getv(out, 'get_horizontal_speed'),
        'heading': getv(out, 'get_heading'),
        'accuracy': getv(out, 'get_horizontal_uncertainty_circular'),
        'utc': getv(out, 'get_utc_timestamp'),
        'sats_used': getv(out, 'get_satellites_used'),
        'fix_count': getv(out, 'get_session_fix_count'),
    }
    log('position-report status=%s lat=%s lon=%s valid=%s' % (st, lat, lon, fix['valid']))
    emit_json(fix)

def on_nmea(client, out):
    try:
        s = out.get_nmea_string()
    except Exception as e:
        return
    if not s:
        return
    try:
        os.makedirs(RUNDIR, exist_ok=True)
        with open(NMEA_PATH, 'a') as f:
            f.write('%s %s' % (time.strftime('%H:%M:%S'), s if s.endswith('\n') else s + '\n'))
        if os.path.getsize(NMEA_PATH) > NMEA_MAX:
            data = open(NMEA_PATH).read()[-NMEA_MAX // 2:]
            open(NMEA_PATH, 'w').write(data)
    except Exception as e:
        log('nmea write err', e)

def on_sv(client, out):
    if not S['sv_seen']:
        S['sv_seen'] = True
        try:
            lst = out.get_list()
            log('gnss-sv-info indication: %d sats listed' % (len(lst) if lst else 0))
        except Exception as e:
            log('sv info err', e)

def on_engine(client, out):
    try:
        st = out.get_engine_state()
    except Exception:
        st = None
    log('engine-state:', st)

# ---------------- health ----------------
def poll_health():
    S['health_id'] = 0
    c = S['client']
    if not S['started'] or c is None:
        return False
    try:
        if not c.is_valid():
            fail('client invalid')
            return False
    except Exception as e:
        fail('client check err: %s' % e)
        return False
    def resp(obj, res, data):
        try:
            c.get_nmea_types_finish(res)
        except Exception as e:
            fail('health request err: %s' % e)
    try:
        c.get_nmea_types(None, 8, None, resp, None)
    except Exception as e:
        fail('health send err: %s' % e)
        return False
    S['health_id'] = GLib.timeout_add_seconds(30, poll_health)
    return False

# ---------------- start sequence ----------------
def on_start(obj, res, data):
    c = S['client']
    try:
        c.start_finish(res)
    except Exception as e:
        fail('loc start err: %s' % e)
        return
    S['started'] = True
    S['sv_seen'] = False
    log('GNSS engine STARTED (session %d)' % SESSION_ID)
    emit_json({'ts': time.time(), 'state': 'started'})
    cancel('health_id')
    S['health_id'] = GLib.timeout_add_seconds(30, poll_health)

def do_start():
    c = S['client']
    inp = make_input(Qmi.MessageLocStartInput)
    inp.set_session_id(SESSION_ID)
    inp.set_minimum_interval_between_position_reports(1000)
    try:
        inp.set_intermediate_report_state(Qmi.LocIntermediateReportState(2))   # DISABLE
        inp.set_fix_recurrence_type(Qmi.LocFixRecurrenceType(1))              # PERIODIC
    except Exception as e:
        log('start params warn:', e)
    log('calling loc start')
    c.start(inp, 15, None, on_start, None)

def on_events_resp(obj, res, data):
    c = S['client']
    try:
        c.register_events_finish(res)
    except Exception as e:
        fail('register_events err: %s' % e)
        return
    log('register_events OK')
    do_start()

def do_events():
    c = S['client']
    inp = make_input(Qmi.MessageLocRegisterEventsInput)
    mask = (int(Qmi.LocEventRegistrationFlag.POSITION_REPORT) |
            int(Qmi.LocEventRegistrationFlag.GNSS_SATELLITE_INFO) |
            int(Qmi.LocEventRegistrationFlag.NMEA) |
            int(Qmi.LocEventRegistrationFlag.ENGINE_STATE))
    inp.set_event_registration_mask(Qmi.LocEventRegistrationFlag(mask))
    c.register_events(inp, 10, None, on_events_resp, None)

def on_nmea_types_resp(obj, res, data):
    c = S['client']
    try:
        c.set_nmea_types_finish(res)
    except Exception as e:
        fail('set_nmea_types err: %s' % e)
        return
    log('set_nmea_types OK')
    do_events()

def do_nmea_types():
    c = S['client']
    inp = make_input(Qmi.MessageLocSetNmeaTypesInput)
    mask = (int(Qmi.LocNmeaType.GGA) | int(Qmi.LocNmeaType.GSA) | int(Qmi.LocNmeaType.GSV) |
            int(Qmi.LocNmeaType.RMC) | int(Qmi.LocNmeaType.VTG))
    inp.set_nmea_types(Qmi.LocNmeaType(mask))
    log('calling set_nmea_types')
    c.set_nmea_types(inp, 10, None, on_nmea_types_resp, None)

def on_client(dev, res, data):
    try:
        client = dev.allocate_client_finish(res)
    except Exception as e:
        fail('allocate LOC client err: %s' % e)
        return
    S['client'] = client
    log('LOC client created:', type(client).__name__)
    for sig, cb in (('position-report', on_position), ('nmea', on_nmea),
                    ('gnss-sv-info', on_sv), ('engine-state', on_engine)):
        try:
            client.connect(sig, cb)
        except Exception as e:
            log('connect', sig, 'err:', e)
    do_nmea_types()

def on_open(dev, res, data):
    try:
        dev.open_finish(res)
    except Exception as e:
        fail('device open err: %s' % e)
        return
    dev.allocate_client(Qmi.Service.LOC, Qmi.CID_NONE, 15, None, on_client, None)

def on_dev(src, res, data):
    try:
        dev = Qmi.Device.new_from_node_finish(res)
    except Exception as e:
        fail('qmi device err: %s' % e)
        return
    S['dev'] = dev
    dev.open(Qmi.DeviceOpenFlags.NONE, 10, None, on_open, None)

def on_bus(src, res, data):
    try:
        bus = Qrtr.Bus.new_finish(res)
    except Exception as e:
        fail('qrtr bus err: %s' % e)
        return
    S['bus'] = bus
    node = bus.get_node(0)
    if node is None:
        fail('no qrtr node 0')
        return
    S['node'] = node
    Qmi.Device.new_from_node(node, None, on_dev, None)

def connect_bus():
    if S['closing']:
        return
    try:
        Qrtr.Bus.new(2000, None, on_bus, None)
    except Exception as e:
        fail('qrtr bus new err: %s' % e)

def main():
    signal.signal(signal.SIGTERM, lambda *a: (S.__setitem__('closing', True), teardown('SIGTERM'), loop.quit()))
    signal.signal(signal.SIGINT, lambda *a: (S.__setitem__('closing', True), teardown('SIGINT'), loop.quit()))
    os.makedirs(RUNDIR, exist_ok=True)
    log('starting (node 0 LOC, session %d)' % SESSION_ID)
    connect_bus()
    loop.run()
    log('exit')

if __name__ == '__main__':
    main()
