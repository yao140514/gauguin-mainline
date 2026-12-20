#!/bin/bash
set -u
cd /home/yao14/gauguin/tmp/mm-src/src
echo "=== peek_client impl ==="
grep -n "mm_shared_qmi_peek_client\|MM_PORT_QMI_FLAG" mm-shared-qmi.c | head -40
echo "=== flags enum ==="
grep -rn "MM_PORT_QMI_FLAG_INDICATION\|MM_PORT_QMI_FLAG_DEFAULT\|MM_PORT_QMI_FLAG_NONE" mm-port.h mm-port-qmi.h mm-port-qmi.c 2>/dev/null | head -30
echo "=== qmi client allocation in mm-port-qmi.c ==="
grep -n "allocate_client\|EXPECT_INDICATIONS\|QMI_DEVICE_OPEN_FLAGS\|qmi_client_new\|g_signal_connect.*indication" mm-port-qmi.c | head -40
