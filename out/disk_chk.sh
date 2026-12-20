#!/bin/sh
echo "=== df ==="; df -h / /tmp /boot 2>&1 | head -8
echo "=== apt/dpkg procs ==="; ps auxww | grep -E "apt|dpkg|unattended" | grep -v grep | head -6
echo "=== big dirs ==="
du -xh --max-depth=1 / 2>/dev/null | sort -h | tail -12
echo "--- var:"
du -xh --max-depth=1 /var 2>/dev/null | sort -h | tail -8
echo "--- cache/apt:"
du -sh /var/cache/apt/archives 2>/dev/null; ls /var/cache/apt/archives/*.deb 2>/dev/null | wc -l
echo "--- home:"
du -xh --max-depth=1 /home 2>/dev/null | sort -h | tail -5
echo "=== dmesg tail ==="; sleep 3; dmesg | tail -6
echo DISKCHK_DONE
