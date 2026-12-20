#!/bin/bash
ssh -o BatchMode=yes root@192.168.0.49 'mount -t debugfs none /sys/kernel/debug 2>/dev/null; head -40 /sys/kernel/debug/regulator/regulator_summary 2>/dev/null; echo ---; ls /sys/bus/usb/devices 2>/dev/null; echo ---; ls /sys/class/udc; echo ---; cat /sys/class/udc/*/state 2>/dev/null'
