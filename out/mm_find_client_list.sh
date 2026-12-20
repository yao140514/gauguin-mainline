#!/bin/bash
cd /home/yao14/gauguin/tmp/mm-src/src
echo "=== where clients allocated per service ==="
grep -rn "QMI_SERVICE_LOC" *.c | head -20
echo "=== probing loop ==="
grep -rn "mm_shared_qmi_peek_client (MM_SHARED_QMI (self), QMI_SERVICE_" mm-shared-qmi.c | head -40
echo "=== mm-shared-qmi client init? ==="
grep -n "qmi_device_allocate_client\|peek_client\|ensure_client" mm-shared-qmi.c | head -20
