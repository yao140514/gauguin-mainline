#!/bin/bash
cd /home/yao14/gauguin/tmp/mm-src/src
grep -n 'peek_client' mm-broadband-modem-qmi.c | head
echo "==="
F=$(grep -n 'mm_port_qmi_peek_client' mm-broadband-modem-qmi.c | head -1 | cut -d: -f1)
echo "first mm_port_qmi_peek_client at line $F"
sed -n "$((F-15)),$((F+30))p" mm-broadband-modem-qmi.c
echo "=== mm_port_qmi_peek_client impl in mm-port-qmi.c ==="
grep -n 'mm_port_qmi_peek_client' mm-port-qmi.c | head
L=$(grep -n '^mm_port_qmi_peek_client' mm-port-qmi.c | head -1 | cut -d: -f1)
[ -n "$L" ] && sed -n "${L},$((L+40))p" mm-port-qmi.c
