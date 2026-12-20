#!/bin/bash
cd /home/yao14/gauguin/tmp/mm-src/src
echo "=== qcom-soc plugin files ==="
ls plugins/qcom-soc/ 2>/dev/null || find . -path '*qcom*' -name '*.c' | head
echo "=== plugin source: class parent ==="
grep -rn "MM_TYPE_BROADBAND_MODEM_QMI\|mm_shared_qmi\|parent_type\|G_DEFINE_TYPE" plugins/qcom-soc/*.c 2>/dev/null | head -20
echo "=== qmi_services usage ==="
grep -n "qmi_services\|service_index" mm-broadband-modem-qmi.c | head -20
echo "=== context of qmi_services loop ==="
L=$(grep -n "static const QmiService qmi_services" mm-broadband-modem-qmi.c | cut -d: -f1)
sed -n "$((L+60)),$((L+140))p" mm-broadband-modem-qmi.c
