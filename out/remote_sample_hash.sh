#!/bin/bash
DEV=/dev/sda35
sample() {
  off=$1; len=$2
  printf "%s %s " "$off" "$len"
  dd if=$DEV bs=1M iflag=skip_bytes,count_bytes skip=$off count=$len 2>/dev/null | sha256sum | awk '{print $1}'
}
echo "=== device samples (1MiB each) ==="
sample 0 1048576
sample 1073741824 1048576
sample 3078522880 1048576
sample 3078619136 1048576
sample 3078715392 1048576
sample 4800000000 1048576
sample 4830693376 1048576
echo REMOTE_SAMPLE_DONE
