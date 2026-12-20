#!/bin/sh
amixer -c 0 cset name='TERT_MI2S_RX Audio Mixer MultiMedia1' 1 >/dev/null 2>&1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
sleep 0.5
echo "--- mixer:"; amixer -c 0 cget name='TERT_MI2S_RX Audio Mixer MultiMedia1' 2>&1 | grep values
su gauguin -s /bin/sh -c 'XDG_RUNTIME_DIR=/run/user/1000 systemctl --user restart wireplumber' 2>&1 | tail -1
sleep 4
echo "=== wpctl status after mixer on + wp restart ==="
su gauguin -s /bin/sh -c 'HOME=/home/gauguin XDG_RUNTIME_DIR=/run/user/1000 wpctl status 2>&1' | sed -n '11,32p'
echo "=== journal ==="
journalctl -b --no-pager 2>/dev/null | grep -iE "no backend|spa\.alsa|profile|Built-in" | tail -6
echo FIXWP2_DONE
