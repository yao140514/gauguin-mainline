#!/bin/bash
K=/home/yao14/gauguin/linux-7.3.7
echo "=== HSTART/HSTOP constants ==="
grep -rn "SWR_HSTART_MIN_VAL\|SWR_HSTOP_MAX_VAL\|SWR_INVALID_PARAM" $K/include/linux/soundwire/*.h $K/drivers/soundwire/*.c $K/drivers/soundwire/*.h 2>/dev/null | head -10
echo "=== bank switch code ==="
grep -n "bank" /home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c | head -40
echo "=== swrm_v1_5_data ==="
sed -n '263,300p' /home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c
echo "=== port params call sites ==="
grep -n "qcom_swrm_set_port_params\|set_port_params\|port_params(" /home/yao14/gauguin/linux-7.3.7/drivers/soundwire/qcom.c | head -15
echo "=== done ==="
