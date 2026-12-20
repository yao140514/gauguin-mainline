#!/bin/bash
lsblk -b -o NAME,SIZE,TYPE,PARTLABEL 2>/dev/null | grep -iE "dtbo|boot|userdata|recovery|cache"
echo "--- by-partlabel ---"
ls -la /dev/disk/by-partlabel/ 2>/dev/null | grep -iE "dtbo|boot|userdata"
echo REMOTE_CHK_PARTS_DONE
