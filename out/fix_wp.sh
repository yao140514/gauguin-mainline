#!/bin/sh
echo "=== mixer now ==="
amixer -c 0 cget name='TERT_MI2S_RX Audio Mixer MultiMedia1' 2>&1 | grep values
amixer -c 0 cget name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 2>&1 | grep values
echo "=== restart wireplumber (user) ==="
su gauguin -s /bin/sh -c 'XDG_RUNTIME_DIR=/run/user/1000 systemctl --user restart wireplumber' 2>&1 | tail -2
sleep 4
echo "=== wpctl status after ==="
su gauguin -s /bin/sh -c 'HOME=/home/gauguin XDG_RUNTIME_DIR=/run/user/1000 wpctl status 2>&1' | sed -n '1,26p'
echo "=== journal after ==="
journalctl -b --no-pager 2>/dev/null | grep -iE "no backend DAIs|spa\.alsa|wireplumber" | tail -6
echo FIXWP_DONE
