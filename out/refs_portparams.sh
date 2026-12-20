#!/bin/bash
L=/home/yao14/gauguin/los24/techpack/audio
echo "=== struct port_params in headers ==="
grep -rn "struct port_params" -A 20 $L/include/soc/*.h $L/soc/*.h 2>/dev/null | head -40
echo "=== swrm_get_port_config field usage ==="
sed -n '650,720p' $L/soc/swr-mstr-ctrl.c
echo REFS_PORT_PARAMS_DONE
