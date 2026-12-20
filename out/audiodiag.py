#!/usr/bin/env python3
"""gauguin audio variant 诊断：定期记录 load/进程/中断，load 高时 sysrq 抓 backtrace。
输出 /root/audiodiag.log。"""
import glob
import os
import subprocess
import time

LOG = "/root/audiodiag.log"
DURATION = 270.0
DUMP_LOAD = 5.0


def read_file(path):
    try:
        with open(path, "r", errors="replace") as f:
            return f.read()
    except Exception:
        return ""


def main():
    try:
        with open("/proc/sys/kernel/sysrq", "w") as f:
            f.write("1")
    except Exception:
        pass
    start = time.time()
    dumped = False
    last_irq = None
    with open(LOG, "a") as out:
        out.write("\n=== audiodiag start %s ===\n" % time.ctime())
        out.flush()
        while time.time() - start < DURATION:
            t = time.time() - start
            load = read_file("/proc/loadavg").strip()
            stat = read_file("/proc/stat").splitlines()[0].strip()
            # R/D 状态进程
            procs = []
            for p in glob.glob("/proc/[0-9]*"):
                comm = read_file(p + "/comm").strip()
                st = read_file(p + "/stat")
                try:
                    rp = st.rindex(")")
                    state = st[rp + 2]
                except Exception:
                    continue
                if state in "RD":
                    wchan = read_file(p + "/wchan").strip()
                    procs.append("%s:%s:%s:%s" % (os.path.basename(p), comm, state, wchan[:40]))
            # 中断差分
            irq = {}
            for line in read_file("/proc/interrupts").splitlines():
                parts = line.split()
                if not parts or not parts[0].endswith(":"):
                    continue
                nums = [int(x) for x in parts[1:9] if x.isdigit()]
                if not nums:
                    continue
                key = parts[0] + " " + " ".join(parts[9:])[:40]
                irq[key] = sum(nums)
            top_irq = ""
            if last_irq is not None:
                delta = sorted(((v - last_irq.get(k, 0), k) for k, v in irq.items()), reverse=True)
                top_irq = "; ".join("%+d %s" % (d, k) for d, k in delta[:5] if d > 0)
            last_irq = irq
            out.write("[%5.1fs] load=%s\n  cpu=%s\n" % (t, load, stat))
            if procs:
                out.write("  R/D(%d): %s\n" % (len(procs), ", ".join(procs[:18])))
            if top_irq:
                out.write("  irqD: %s\n" % top_irq)
            out.flush()
            try:
                os.fsync(out.fileno())
            except Exception:
                pass
            try:
                lv = float(load.split()[0])
            except Exception:
                lv = 0.0
            if lv > DUMP_LOAD and not dumped:
                dumped = True
                out.write("=== load>%.0f: sysrq l + w ===\n" % DUMP_LOAD)
                out.flush()
                for ch in ("l", "w"):
                    try:
                        with open("/proc/sysrq-trigger", "w") as f:
                            f.write(ch)
                    except Exception as e:
                        out.write("sysrq %s err: %s\n" % (ch, e))
                    time.sleep(0.7)
                time.sleep(1.5)
                try:
                    r = subprocess.run(["dmesg"], capture_output=True, text=True, timeout=20)
                    lines = r.stdout.splitlines()
                    out.write("\n".join(lines[-260:]) + "\n")
                except Exception as e:
                    out.write("dmesg err: %s\n" % e)
                out.flush()
                try:
                    os.fsync(out.fileno())
                except Exception:
                    pass
            time.sleep(2.0)


if __name__ == "__main__":
    main()
