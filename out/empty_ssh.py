import pty, os, sys, time, select

cmd = sys.argv[1:] or ["echo MAGIC_OK"]
pid, fd = pty.fork()
if pid == 0:
    os.execvp("ssh", ["ssh", "-o", "StrictHostKeyChecking=no", "-o", "UserKnownHostsFile=/dev/null",
                      "-o", "ConnectTimeout=6", "-o", "PreferredAuthentications=password,keyboard-interactive",
                      "-o", "PubkeyAuthentication=no", "-o", "NumberOfPasswordPrompts=1",
                      "root@192.168.0.56"] + cmd)
out = b""
sent = False
deadline = time.time() + 15
while time.time() < deadline:
    r, _, _ = select.select([fd], [], [], 1.0)
    if not r:
        continue
    try:
        data = os.read(fd, 2048)
    except OSError:
        break
    if not data:
        break
    out += data
    if (b"password" in out.lower()) and not sent:
        os.write(fd, b"\r")
        sent = True
print(out.decode(errors="replace")[-1200:])
