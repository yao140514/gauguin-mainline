#!/usr/bin/env python3
# 设备端：流式 HTTP 服务，直接读块设备发给客户端（不落盘）
# GET /boot.img      -> /dev/sde55 前 128 MiB
# GET /userdata.img  -> /dev/sda35 前 4608 MiB (ext4 fs size)
import sys, socketserver, http.server

BOOT = "/dev/sde55"
DATA = "/dev/sda35"
BOOT_SIZE = 134217728            # 128 MiB (whole boot partition)
DATA_SIZE = 1179648 * 4096       # 4608 MiB (ext4 block count * block size)


class Handler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, fmt, *args):
        sys.stderr.write("%s %s\n" % (self.address_string(), fmt % args))

    def do_HEAD(self):
        self._serve(True)

    def do_GET(self):
        self._serve(False)

    def _serve(self, head_only):
        path = self.path.split("?")[0]
        if path == "/boot.img":
            dev, size = BOOT, BOOT_SIZE
        elif path == "/userdata.img":
            dev, size = DATA, DATA_SIZE
        else:
            self.send_response(404)
            self.send_header("Content-Length", "0")
            self.end_headers()
            return

        start, end = 0, size - 1
        status = 200
        rng = self.headers.get("Range")
        if rng and rng.startswith("bytes="):
            spec = rng[6:].split(",")[0].strip()
            a, _, b = spec.partition("-")
            try:
                if a == "":
                    start = max(0, size - int(b))
                    end = size - 1
                else:
                    start = int(a)
                    end = int(b) if b else size - 1
            except ValueError:
                pass
            if start > end or start >= size:
                self.send_response(416)
                self.send_header("Content-Range", "bytes */%d" % size)
                self.end_headers()
                return
            end = min(end, size - 1)
            status = 206

        length = end - start + 1
        self.send_response(status)
        self.send_header("Content-Type", "application/octet-stream")
        self.send_header("Content-Length", str(length))
        self.send_header("Accept-Ranges", "bytes")
        if status == 206:
            self.send_header("Content-Range", "bytes %d-%d/%d" % (start, end, size))
        self.end_headers()
        if head_only:
            return

        with open(dev, "rb", buffering=0) as f:
            f.seek(start)
            remaining = length
            try:
                while remaining > 0:
                    chunk = f.read(min(4 * 1024 * 1024, remaining))
                    if not chunk:
                        break
                    self.wfile.write(chunk)
                    remaining -= len(chunk)
            except (BrokenPipeError, ConnectionResetError):
                pass


class Server(socketserver.ThreadingMixIn, http.server.HTTPServer):
    allow_reuse_address = True
    daemon_threads = True


if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8899
    srv = Server(("0.0.0.0", port), Handler)
    print("serving on 0.0.0.0:%d" % port, flush=True)
    srv.serve_forever()
