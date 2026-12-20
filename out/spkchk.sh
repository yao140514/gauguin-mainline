#!/bin/sh
echo "=== uname/uptime ==="; uname -a; uptime
echo "=== spk-route status ==="; systemctl status spk-route --no-pager 2>&1 | head -12
journalctl -u spk-route -n 10 --no-pager 2>&1 | tail -6
echo "=== mixer now ==="
amixer -c 0 cget name='TERT_MI2S_RX Audio Mixer MultiMedia1' 2>&1 | grep values
amixer -c 0 cget name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 2>&1 | grep values
for n in 'Digital PCM Volume' 'Analog PCM Volume'; do printf "%s: " "$n"; amixer -c 0 cget name="$n" 2>&1 | grep -m1 values; done
echo "=== audio procs ==="; ps auxww | grep -E "pipewire|wireplumber|pulse|thorium|chrom|firefox|mpv|totem|rhythmbox|lollypop|gnome-music|amberol" | grep -v grep | head -8
echo "=== pw tools ==="; which pw-play pw-cli pactl 2>&1
echo "=== dmesg recent audio ==="; dmesg | grep -E "Q6RT open|Q6PREP|Q6EV op=0x1008|Main AMP|cs35l41" | tail -12
echo "=== card pcm ==="; cat /proc/asound/card0/pcm0p/sub0/status 2>/dev/null | head -3; cat /proc/asound/cards | head -4
echo SPKCHK_DONE
