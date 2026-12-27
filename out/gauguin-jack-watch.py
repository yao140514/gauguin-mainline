#!/usr/bin/env python3
"""gauguin: 监听 WCD9370 MBHC 耳机插拔 (input EV_SW) 并自动切换音频通路。

设备: /dev/input/eventN, name 含 "Headset Jack" (sound/core/jack.c 创建)。
插拔判断: ioctl EVIOCGSW 读 SW 位, 任意插入位(HP/MIC/LINEOUT/PHYSICAL)为 1 即视为已插入。
切换动作: 调用 /usr/local/bin/gauguin-hp-route.sh hp|spk
"""
import array
import fcntl
import glob
import os
import select
import struct
import subprocess
import sys
import time

ROUTE = "/usr/local/bin/gauguin-hp-route.sh"
EV_SYN = 0x00
EV_SW = 0x05
SW_HEADPHONE_INSERT = 0x02
SW_MICROPHONE_INSERT = 0x04
SW_LINEOUT_INSERT = 0x06
SW_JACK_PHYSICAL_INSERT = 0x07
PLUG_BITS = ((1 << SW_HEADPHONE_INSERT) | (1 << SW_MICROPHONE_INSERT) |
             (1 << SW_LINEOUT_INSERT) | (1 << SW_JACK_PHYSICAL_INSERT))

EVENT_FMT = "llHHi"
EVENT_SIZE = struct.calcsize(EVENT_FMT)
DEBOUNCE = 0.35  # 秒：插拔瞬间 MBHC 可能连续上报多次类型切换

# 保持 WCD9370 SoundWire 总线/从设备常醒（power/control=on）：
# 默认 3s 自动挂起后总线时钟停止，codec 的带内中断无法送达主机，
# MBHC 的插入/拔出事件会丢 -> 拔掉耳机后重插不识别。
SW_KEEP_AWAKE = [
    "/sys/bus/soundwire/devices/sdw:2:0:0217:010a:00:4/power/control",
    "/sys/bus/soundwire/devices/sdw:3:0:0217:010a:00:3/power/control",
    "/sys/devices/platform/soc@0/3210000.soundwire/power/control",
    "/sys/devices/platform/soc@0/3230000.soundwire/power/control",
]


def keep_sdw_awake():
    for p in SW_KEEP_AWAKE:
        try:
            with open(p, "w") as f:
                f.write("on\n")
        except OSError as e:
            log("keep-awake %s: %s" % (p, e))


def log(msg):
    print(time.strftime("%Y-%m-%d %H:%M:%S"), msg, flush=True)


def find_device():
    for path in sorted(glob.glob("/sys/class/input/event*")):
        try:
            with open(os.path.join(path, "device", "name")) as f:
                name = f.read().strip()
        except OSError:
            continue
        if "Headset Jack" in name:
            return "/dev/input/" + os.path.basename(path)
    return None


def read_sw(dev):
    """ioctl EVIOCGSW 读取当前 switch 位图 (返回已解码的 int 位图)。"""
    EVIOCGSW = (2 << 30) | (8 << 16) | (ord('E') << 8) | 0x1b
    buf = bytearray(8)
    with open(dev, "rb") as f:
        fcntl.ioctl(f, EVIOCGSW, buf, True)
    return struct.unpack("=Q", bytes(buf))[0]


def run_route(mode):
    r = subprocess.run([ROUTE, mode])
    log("route -> %s (rc=%d)" % (mode, r.returncode))


def main():
    dev = None
    mask = 0
    current = None
    keep_sdw_awake()
    log("keep soundwire awake: power/control=on")
    # 等设备与 card0 控件就绪
    while True:
        dev = find_device()
        if dev:
            try:
                mask = read_sw(dev)
                break
            except OSError:
                pass
        time.sleep(1)

    log("jack device %s initial SW mask=0x%x" % (dev, mask))
    plugged = bool(mask & PLUG_BITS)
    current = plugged
    run_route("hp" if plugged else "spk")

    fd = os.open(dev, os.O_RDONLY)
    pending_deadline = None
    buf = b""
    while True:
        timeout = None
        if pending_deadline is not None:
            timeout = max(0.0, pending_deadline - time.monotonic())
        r, _, _ = select.select([fd], [], [], timeout)
        if r:
            try:
                data = os.read(fd, EVENT_SIZE * 64)
            except OSError as e:
                log("read error: %s, reopen in 1s" % e)
                os.close(fd)
                time.sleep(1)
                while True:
                    dev = find_device()
                    if dev:
                        try:
                            fd = os.open(dev, os.O_RDONLY)
                            break
                        except OSError:
                            pass
                    time.sleep(1)
                buf = b""
                continue
            if not data:
                log("EOF from %s, reopen in 1s" % dev)
                os.close(fd)
                time.sleep(1)
                while True:
                    dev = find_device()
                    if dev:
                        try:
                            fd = os.open(dev, os.O_RDONLY)
                            break
                        except OSError:
                            pass
                    time.sleep(1)
                buf = b""
                continue
            buf += data
            while len(buf) >= EVENT_SIZE:
                ev = struct.unpack(EVENT_FMT, buf[:EVENT_SIZE])
                buf = buf[EVENT_SIZE:]
                ev_type, ev_code, ev_value = ev[2], ev[3], ev[4]
                if ev_type == EV_SW:
                    log("EV_SW code=%d value=%d" % (ev_code, ev_value))
                    pending_deadline = time.monotonic() + DEBOUNCE
        if pending_deadline is not None and time.monotonic() >= pending_deadline:
            pending_deadline = None
            try:
                mask = read_sw(dev)
            except OSError as e:
                log("EVIOCGSW error: %s" % e)
                continue
            plugged = bool(mask & PLUG_BITS)
            log("debounced SW mask=0x%x plugged=%s" % (mask, plugged))
            if plugged != current:
                current = plugged
                run_route("hp" if plugged else "spk")


if __name__ == "__main__":
    sys.exit(main())