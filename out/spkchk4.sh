#!/bin/sh
echo "=== inspect 39 ==="
su gauguin -s /bin/sh -c 'HOME=/home/gauguin XDG_RUNTIME_DIR=/run/user/1000 timeout 5 wpctl inspect 39' 2>&1 | head -40
echo SPKCHK4_DONE
