#!/bin/bash
V=/home/yao14/gauguin/los24/techpack/audio/soc/swr-mstr-ctrl.c
echo "=== swrm_slvdev_datapath_control ==="
grep -n "swrm_slvdev_datapath_control\|slvdev_datapath_control" $V | head
awk '/static int swrm_slvdev_datapath_control|int swrm_slvdev_datapath_control/{f=1} f{print NR": "$0} f&&/^}/{exit}' $V | head -220
echo V_SLVDEV2_DONE
