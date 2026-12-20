#!/usr/bin/env python3
# 监听音量键事件（event1=resin/音量下, event4=gpio-keys/音量上）并写 /root/volkey_test.log
import struct, select, time, os

FMT = 'llHHi'  # x86_64/aarch64 input_event: tv_sec(ll), tv_usec(ll), type(H), code(H), value(i)
SIZE = struct.calcsize(FMT)
devs = {
    '/dev/input/event1': 'pm8941_resin(VolumeDown)',
    '/dev/input/event4': 'gpio-keys(VolumeUp)',
}
fds = {}
for path, label in devs.items():
    try:
        fd = os.open(path, os.O_RDONLY | os.O_NONBLOCK)
        fds[fd] = label
    except Exception as e:
        print('open fail', path, e)

log = open('/root/volkey_test.log', 'a')
log.write("=== listen start %s ===\n" % time.strftime('%T'))
log.flush()
end = time.time() + 90
while time.time() < end and fds:
    try:
        r, _, _ = select.select(list(fds), [], [], 1.0)
    except Exception:
        break
    for fd in r:
        try:
            data = os.read(fd, SIZE * 64)
        except Exception:
            continue
        n = len(data) // SIZE
        for i in range(n):
            sec, usec, typ, code, val = struct.unpack(FMT, data[i*SIZE:(i+1)*SIZE])
            if typ == 1:  # EV_KEY
                log.write("%s %s type=EV_KEY code=%d value=%d\n" % (time.strftime('%T'), fds[fd], code, val))
                log.flush()
log.write("=== listen end %s ===\n" % time.strftime('%T'))
log.close()
