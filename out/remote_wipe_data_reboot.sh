#!/bin/bash
echo "=== pre-sync ==="
sync
echo "=== wipe metadata ==="
M=/dev/disk/by-partlabel/metadata
if [ -b "$M" ]; then
  if command -v wipefs >/dev/null 2>&1; then wipefs -a "$M" 2>&1 || true; fi
  dd if=/dev/zero of="$M" bs=1M count=16 conv=fsync 2>&1 | tail -1
fi
echo "=== wipe userdata ==="
U=/dev/disk/by-partlabel/userdata
if command -v wipefs >/dev/null 2>&1; then wipefs -a "$U" 2>&1 || true; fi
dd if=/dev/zero of="$U" bs=1M count=64 conv=fsync 2>&1 | tail -1
echo "=== wipe cache head ==="
C=/dev/disk/by-partlabel/cache
if [ -b "$C" ]; then
  if command -v wipefs >/dev/null 2>&1; then wipefs -a "$C" 2>&1 || true; fi
  dd if=/dev/zero of="$C" bs=1M count=16 conv=fsync 2>&1 | tail -1
fi
echo "=== done, rebooting (no sync after userdata wipe) ==="
echo WIPE_DATA_DONE
reboot -f
