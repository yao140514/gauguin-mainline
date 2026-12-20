#!/bin/sh
echo "=== before ==="; df -h / | tail -1
echo "=== resize2fs online grow ==="
resize2fs /dev/sda35 2>&1 | tail -6
echo "=== after ==="; df -h / | tail -1
echo GROW_DONE
