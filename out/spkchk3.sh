#!/bin/sh
echo "=== wpctl inspect 39 ==="
su gauguin -s /bin/sh -c 'HOME=/home/gauguin XDG_RUNTIME_DIR=/run/user/1000 wpctl inspect 39 2>&1' | head -50
echo "=== pw-cli enum profile ==="
su gauguin -s /bin/sh -c 'XDG_RUNTIME_DIR=/run/user/1000 timeout 5 pw-cli e 39 Profile 2>&1' | head -30
echo "=== pipewire/alsa journal (boot) ==="
journalctl -b --no-pager 2>/dev/null | grep -iE "spa\.alsa|alsa-card|api\.alsa|snd_|PCM" | tail -25
echo SPKCHK3_DONE
