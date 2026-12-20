#!/bin/bash
R=/home/yao14/gauguin/ubuntu/root
for f in usr/bin/weston usr/bin/phosh usr/bin/phoc usr/local/bin/consolehub usr/local/bin/weston-gpu-start etc/systemd/system/weston.service etc/xdg/weston/weston.ini etc/systemd/system/phosh.service usr/lib/systemd/system/phosh.service usr/bin/nmcli usr/bin/wireplumber usr/bin/pipewire usr/bin/ssh; do
  if [ -e "$R/$f" ]; then echo "YES $f"; else echo "no  $f"; fi
done
echo "=== fonts"
ls $R/usr/share/fonts/truetype 2>/dev/null | head
echo "=== env"
cat $R/etc/environment 2>/dev/null
echo "=== users"
grep -c gauguin $R/etc/passwd 2>/dev/null
grep gauguin $R/etc/passwd 2>/dev/null
echo "=== ss/ units"
ls $R/usr/lib/systemd/system/ 2>/dev/null | grep -E "phosh|seatd|bluetooth\.service|NetworkManager\.service|pipewire|wireplumber" | head -12
echo "=== wants"
ls $R/etc/systemd/system/ 2>/dev/null | grep -E "graphical|default" | head
cat $R/etc/systemd/system/default.target 2>/dev/null | head -2
ls $R/etc/systemd/system/graphical.target.wants 2>/dev/null | head -8
echo "=== nm"
ls $R/etc/NetworkManager/system-connections 2>/dev/null
echo "=== iio"
ls $R/usr/libexec/iio-sensor-proxy 2>/dev/null; ls $R/usr/local/lib/aarch64-linux-gnu 2>/dev/null | head
echo CHK_TREE_DONE
