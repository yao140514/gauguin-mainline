#!/bin/sh
echo "=== wireplumber journal ==="
journalctl -u wireplumber -n 8 --no-pager 2>&1 | tail -6
journalctl _COMM=wireplumber -n 25 2>/dev/null | tail -15
echo "=== wpctl status ==="
which wpctl
su gauguin -s /bin/sh -c 'HOME=/home/gauguin XDG_RUNTIME_DIR=/run/user/1000 wpctl status 2>&1' | head -50
echo "=== pw nodes ==="
su gauguin -s /bin/sh -c 'XDG_RUNTIME_DIR=/run/user/1000 pw-cli list-objects Node 2>&1' | grep -E "node\.name|media\.class|node\.description" | head -24
echo SPKCHK2_DONE
