#!/bin/sh
echo "=== ps auxww (first 45) ==="; ps auxww | head -45
echo "=== session 26 ==="; loginctl session-status 26 --no-pager 2>&1 | head -25
echo "=== phosh/phoc ==="; pgrep -a phosh; pgrep -a phoc; pgrep -a gnome-shell
echo "=== journal phosh-related ==="; journalctl -b --no-pager 2>/dev/null | grep -iE "phosh|phoc|gnome-session" | tail -15
echo "=== first watchdog lines ==="; journalctl -b --no-pager 2>/dev/null | grep -n "watchdog did not stop" | head -3
echo "=== dmesg first watchdog context ==="; dmesg | grep -n -B4 -A2 "watchdog did not stop" | head -16
echo "=== units mentioning watchdog ==="; grep -rln "watchdog" /etc/systemd/system /lib/systemd/system 2>/dev/null | head -15
echo "=== timers ==="; systemctl list-timers --no-pager 2>&1 | head -12
echo "=== dmesg drm/panel ==="; dmesg | grep -iE "drm|dsi|panel|backlight|fbcon|fb0" | tail -20
echo DONE2
