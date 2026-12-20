#!/bin/sh
LOG=/tmp/disp.log
: > $LOG
echo "=== uname/uptime ===" >> $LOG
uname -rv >> $LOG 2>&1
uptime >> $LOG 2>&1

echo "=== dmesg dpu/dsi/panel ===" >> $LOG
dmesg | grep -iE 'dpu|dsi|vblank|commit done|panel|kept on|drm|backlight|wled' | tail -60 >> $LOG 2>&1

echo "=== dmesg errors ===" >> $LOG
dmesg | grep -iE 'error|fail|timeout|stall|rcu' | tail -40 >> $LOG 2>&1

echo "=== drm state ===" >> $LOG
ls -l /sys/class/drm/ 2>&1 >> $LOG
for c in /sys/class/drm/*/status /sys/class/drm/*/enabled; do
	[ -e "$c" ] && echo "$c: $(cat $c 2>/dev/null)" >> $LOG
done

echo "=== backlight ===" >> $LOG
ls /sys/class/backlight/ >> $LOG 2>&1
for b in /sys/class/backlight/*/brightness /sys/class/backlight/*/actual_brightness /sys/class/backlight/*/bl_power /sys/class/backlight/*/power/control; do
	[ -e "$b" ] && echo "$b: $(cat $b 2>/dev/null)" >> $LOG
done

echo "=== fb/console blank ===" >> $LOG
cat /sys/module/kernel/parameters/consoleblank 2>/dev/null >> $LOG
cat /proc/sys/kernel/printk 2>/dev/null >> $LOG
ls -l /dev/fb* 2>/dev/null >> $LOG

echo "=== input devices (power key) ===" >> $LOG
cat /proc/bus/input/devices 2>/dev/null | grep -iE 'Name=|Handlers=|EV=' | head -40 >> $LOG

echo "=== processes (compositor/session) ===" >> $LOG
ps aux 2>/dev/null | grep -iE 'weston|wayland|Xorg|xwayland|gnome|phoc|sway|labwc|sddm|gdm|lightdm|wlroots' | grep -v grep >> $LOG 2>&1

echo "=== DONE ===" >> $LOG
