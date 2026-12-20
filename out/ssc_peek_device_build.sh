#!/bin/bash
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 'pgrep -fa "meson|ninja|cc1|scp" | head -8; ls -la /root/ssc-build/*.tar.gz 2>/dev/null; ls /root/ssc-build/hexagonrpc-pr31 2>/dev/null | head -5; ls -la /usr/local/bin/hexagonrpcd* 2>/dev/null'
echo PEEK_DONE
