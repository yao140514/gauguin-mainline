#!/bin/bash
R="/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers"
echo "=== dmesg wcd/pdm/irq ==="
dmesg | grep -iE "wcd|pdm|thermal|watchdog|swr" | tail -10
echo "=== interrupts wcd ==="
grep -iE "wcd|soundwire|swr|3210000" /proc/interrupts | head -10
echo "=== codec key regs BEFORE play (mixer already set from s16? re-set) ==="
amixer -c 0 cset name='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
amixer -c 0 cset name='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
amixer -c 0 cset name='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
amixer -c 0 cset name='RX_EAR Mode Switch' 1 >/dev/null
amixer -c 0 cset name='RDAC3_MUX' 'RX1' >/dev/null
amixer -c 0 cset name='EAR_RDAC Switch' 1 >/dev/null
amixer -c 0 cset name='HPHL Switch' 1 >/dev/null
amixer -c 0 cset name='EAR_PA Volume' 0 >/dev/null
amixer -c 0 cset name='RX_RX0 Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_RX0 Mix Digital Volume' 84 >/dev/null
amixer -c 0 cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null
for a in 3008 3009 300a 300b 3408 3409 340d 340e 340f 344e 344f 3450 30a4; do
  grep -i "^$a:" "$R"
done
aplay -D hw:0,0 /tmp/t5.wav >/dev/null 2>&1 &
AP=$!
sleep 1.2
echo "=== codec key regs DURING play ==="
for a in 3008 3009 300a 300b 3408 3409 340d 340e 340f 344e 344f 3450 30a4; do
  grep -i "^$a:" "$R"
done
echo "=== interrupts during ==="
grep -iE "wcd|soundwire|3210000" /proc/interrupts | head -5
wait $AP
echo "=== last dmesg ==="
dmesg | tail -6
