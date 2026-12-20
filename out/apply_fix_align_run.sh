#!/bin/bash
set -e
W=/mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
F=/home/yao14/gauguin/edk2-msm/Silicon/Qualcomm/sm7225/Library/PlatformMemoryMapLib/PlatformMemoryMapLib.c
cp "$F" "$F.bak-mmu-r1"
python3 $W/fix_sm7225_memmap_align.py
python3 $W/uefi_check_alignment.py
echo APPLY_FIX_DONE
