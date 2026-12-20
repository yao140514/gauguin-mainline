#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
V=/home/yao14/gauguin/los24/techpack/audio/soc/swr-mstr-ctrl.c
echo "=== mainline qcom.c offset defines (PORT/HCTRL) ==="
grep -nE "define SWRM_.*(PORT|HCTRL|CTRL)" $K/drivers/soundwire/qcom.c | head -50
echo "=== mainline qcom_swrm_transport_params ==="
awk '/qcom_swrm_transport_params\(struct/{f=1} f{print NR": "$0} f&&/^}/{exit}' $K/drivers/soundwire/qcom.c | head -160
echo "=== vendor HCTRL refs ==="
grep -nE "HCTRL|hstart|hstop|swrm_mcp_port_hctrl|SWRM_MCP_PORT" $V | head -50
echo REFS_HCTRL_DONE
