#!/bin/bash
cd /home/yao14/gauguin/tmp || exit 1
rm -rf fxdeb && mkdir fxdeb
dpkg-deb -x /mnt/f/firefox_162.0.1_arm64.deb fxdeb 2>&1 | tail -2
dpkg-deb -I /mnt/f/firefox_162.0.1_arm64.deb 2>/dev/null | grep -E '^ (Package|Version|Architecture|Installed-Size)'
ls -la fxdeb/usr/lib/firefox/libxul.so
stat -c 'size=%s perm=%a mtime=%y' fxdeb/usr/lib/firefox/libxul.so
sha256sum fxdeb/usr/lib/firefox/libxul.so
ls fxdeb/usr/lib/firefox/ | head -20
