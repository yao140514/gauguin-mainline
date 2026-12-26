#!/bin/sh
echo "=== uptime / date ==="; uptime; date
echo "=== systemctl failed ==="; systemctl --failed --no-pager 2>&1 | head -12
echo "=== target/session ==="; systemctl get-default; systemctl is-active graphical.target lightdm greetd 2>&1
echo "=== processes ==="; ps aux | grep -E "phosh|gnome|wireplumber|pipewire|greetd|Xwayland|phoc|weston|sway" | grep -v grep | head -20
echo "=== who/loginctl ==="; who; loginctl list-sessions --no-pager 2>&1 | head -8
echo "=== watchdog systemd ==="; systemctl show -p RuntimeWatchdogUSec -p RebootWatchdogUSec 2>&1
echo "=== watchdog devs ==="; ls -l /dev/watchdog* 2>&1; ls /sys/class/watchdog/ 2>&1
for w in /sys/class/watchdog/watchdog*; do echo "$w: id=$(cat $w/identity 2>/dev/null) state=$(cat $w/state 2>/dev/null) timeout=$(cat $w/timeout 2>/dev/null)"; done 2>/dev/null
echo "=== holder of watchdog ==="; for p in /proc/[0-9]*; do ls -l $p/fd 2>/dev/null | grep -q watchdog && echo "$p: $(tr '\0' ' ' < $p/cmdline 2>/dev/null)"; done 2>/dev/null | head -5
echo "=== journal err ==="; journalctl -p err -n 12 --no-pager 2>&1 | tail -12
echo "=== dmesg tail ==="; dmesg | tail -8
echo DONE_SYSCHK
