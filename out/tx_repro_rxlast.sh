#!/bin/sh
echo "=== scenario: TX mixer ON, then RX mixer ON (session port_id ends as RX 113) ==="
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null 2>&1
amixer -c 0 cget name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' | tail -1
amixer -c 0 cget name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' | tail -1
N=$(dmesg | wc -l)
timeout 8 arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 -d 2 /tmp/rec_rxlast.wav >/tmp/arec_rxlast.log 2>&1
echo "rc=$?"
cat /tmp/arec_rxlast.log
echo "=== new dmesg lines ==="
M=$(dmesg | wc -l); echo "N=$N M=$M"
dmesg | tail -n +$((N+1)) | tail -60
echo "=== restore TX-only routing ==="
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0 >/dev/null 2>&1
amixer -c 0 cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1 >/dev/null 2>&1
N=$(dmesg | wc -l)
timeout 8 arecord -D hw:0,0 -f S16_LE -r 48000 -c 2 -d 2 /tmp/rec_txonly.wav >/tmp/arec_txonly.log 2>&1
echo "rc2=$?"
cat /tmp/arec_txonly.log
M=$(dmesg | wc -l); echo "N2=$N M2=$M"
dmesg | tail -n +$((N+1)) | tail -60
