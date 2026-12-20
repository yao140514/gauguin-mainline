#!/bin/sh
# 清理历史实验遗留，只保留 vendor handset 听筒路径，播放并抓寄存器
C="amixer -c 0 cset name"

echo "=== 1) 复位 RX HPH Mode 为 CLS_H_NORMAL ==="
$C='RX HPH Mode' 'CLS_H_NORMAL' 2>&1 | tail -1

echo "=== 2) 关闭耳机/回声/RX1 等遗留路径 ==="
$C='HPHL Switch' 0 >/dev/null 2>&1
$C='HPHR Switch' 0 >/dev/null 2>&1
$C='HPHL_RDAC Switch' 0 >/dev/null 2>&1
$C='HPHR_RDAC Switch' 0 >/dev/null 2>&1
$C='HPHL_COMP Switch' 0 >/dev/null 2>&1
$C='HPHR_COMP Switch' 0 >/dev/null 2>&1
$C='RX MIX TX0 MUX' 'ZERO' >/dev/null 2>&1
$C='RX_MACRO RX1 MUX' 'ZERO' >/dev/null 2>&1
$C='RX INT1_1 MIX1 INP0' 'ZERO' >/dev/null 2>&1
$C='RX INT1 DEM MUX' 'NORMAL_DSM_OUT' >/dev/null 2>&1
echo "  done"

echo "=== 3) 打开 vendor handset 听筒路径 ==="
$C='RX_MACRO RX0 MUX' 'AIF1_PB' >/dev/null
$C='RX INT0_1 MIX1 INP0' 'RX0' >/dev/null
$C='RX INT0 DEM MUX' 'CLSH_DSM_OUT' >/dev/null
$C='RX_EAR Mode Switch' 1 >/dev/null
$C='RDAC3_MUX' 'RX1' >/dev/null
$C='EAR_RDAC Switch' 1 >/dev/null
$C='CLSH PA Switch' 1 >/dev/null
$C='EAR_PA Volume' 0 >/dev/null
$C='RX_RX0 Digital Volume' 84 >/dev/null
$C='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 1 >/dev/null
echo "  done"

echo "=== 4) 生成测试音 /tmp/t9.wav (440Hz, 2ch, 48k, 8s) ==="
python3 - <<'PY'
import wave, math, struct
sr=48000; dur=8; f=440
w=wave.open('/tmp/t9.wav','wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(sr)
buf=bytearray()
for i in range(int(sr*dur)):
    v=int(12000*math.sin(2*math.pi*f*i/sr))
    buf += struct.pack('<hh', v, v)
w.writeframes(bytes(buf)); w.close()
print("wav ok")
PY
ls -l /tmp/t9.wav

dmesg -c >/dev/null 2>&1
echo "=== 5) 播放 8 秒 ==="
aplay -D hw:0,0 /tmp/t9.wav >/tmp/ap.log 2>&1 &
AP=$!
sleep 2

echo "--- 播放中 codec 寄存器 ---"
R=/sys/kernel/debug/regmap/sdw:3:0:0217:010a:00:3-wcd937x_csr/registers
for a in 3008 3009 300a 300b 30a4 3450 3465; do
  grep -E "^$a:" $R | sed 's/^/  /'
done
echo "--- 播放中 rxmacro 寄存器 ---"
M=/sys/kernel/debug/regmap/3200000.rxmacro-rx_macro/registers
for a in 400 404 408 40c 410 414 480 200 20c 238 240; do
  grep -E "^0*$a:" $M | sed 's/^/  /'
done
echo "--- 播放中 slave DP1 ---"
S=/sys/kernel/debug/soundwire/master-2-0/sdw:2:0:0217:010a:00:4/registers
grep -E "^ *(102|103|120|122|130|132)	" $S | sed 's/^/  /'
echo "--- 播放中 master port1 ---"
grep -E "0x1124:" /sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers

wait $AP
echo "--- aplay ---"
cat /tmp/ap.log
echo "=== 播放期间 dmesg（过滤噪音）==="
dmesg | grep -viE "novatek|ath10k|panel|dsi|dpu|wlan" | tail -15
