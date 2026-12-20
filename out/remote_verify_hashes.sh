#!/bin/bash
echo "=== boot sha256 (sde55 first 128MiB) ==="
dd if=/dev/sde55 bs=4M count=32 2>/dev/null | sha256sum
echo "=== userdata sha256 (sda35 first 4831741952 bytes = 4608MiB) ==="
head -c 4831741952 /dev/sda35 | sha256sum
echo REMOTE_VERIFY_DONE
