
---

## 续11：一次深度排查（2026-12-19 10:40 ~ 10:58）——clean 状态 + audio-routing + #110

### 用户输入
- "没声，一次排查完"

### 本轮排查措要点
1. 确认 mainline 的 flow_mode 常量：SDW_PORT_FLOW_MODE_ISOCH=0、SDW_PORT_DATA_MODE_NORMAL=0
   → 之前怀疑的 slave DP1 PortCtrl(0x102)=0 属正常值，排除。
2. 确认 FE→BE 播放路由控件名 'RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 存在且为 [on]。
3. 播放中 dump 全卡 DAPM（/sys/kernel/debug/asoc/<card>/...），全部 On：
   - q6 路由：RX_CODEC_DMA_RX_0 Audio Mixer On(in1 out2)
   - q6afe：RX_CODEC_DMA_RX_0 Playback On stream active
   - rxmacro：RX_MACRO_AIF1 Playback On、RX AIF1 PB On、RX0/RX1 MUX→RX_RX0/RX_RX1→INT0_1/INT1_1 MIX1 INP0→INTERP→SEC MIX→MIX2→DEM MUX→HPHL_OUT/HPHR_OUT 全 On
   - codec：EAR PGA/EAR_RDAC/RDAC3/RX1/RX2 等全 On
   - dmesg 无错误（仅 SWR read FIFO underflow 噪音）
4. 发现 DAPM 断点：rxmacro 的 HPHL_OUT 没有下游连接、codec 的 IN1_HPHL 无来自 HPHL_OUT 的输入
   → 我们的 &sound 没有 audio-routing！对照 qcm6490-idp.dts / sm8250-mtp.dts 都有：
     "IN1_HPHL","HPHL_OUT"、"IN2_HPHR","HPHR_OUT" 等。
5. 对照 mainline 官方 wcd937x 参考板 qcm6490-idp.dts（同用 wcd937x）：
   - 其 codec 节点、swr0/swr1 的 mapping/channel-mapping 与我们一致
   - 其声卡节点有 audio-routing（我们缺）
6. 摸清 mixer 污染：/var/lib/alsa/asound.state 在开机时由 alsa-restore.service 自动恢复，
   文件中保存的是历次实验遗留：RX HPH Mode=CLS_H_HIFI、HPHL/HPHR Switch/PA 全开、
   RX MIX TX0 MUX=RX_MIX0（echo） 等。→ 之前每次测试都在“脏状态”上叠加！
7. 读 wcd937x.c 的 rx_hph_mode_put：发现 `if (!mode_val) mode_val = CLS_AB;`
   → 用户态选 CLS_H_NORMAL(0) 会被偷偷改成 CLS_AB；
   vendor 的手set 路径靠“不写该控件”保留上电默认 hph_mode=0(NORMAL)。
   → 无法通过 mixer 设成 NORMAL（除非改驱动）。
8. 另查：wcd_clsh_v3_state_ear(NORMAL/HIFI等) 各模式写入的寄存器；
   读/比较 vendor PDM_WD_CTL0 写法（0x17/0x13 vs mainline 0x07/0x03，bit4 差异，暂未改）等。

### 本轮内核修改（都在 WSL 内核树上，已备份）
- DTS sm7225-xiaomi-gauguin.dts（备份 .bak-rtng），补丁 out/patch_dts_routing.py：
  &sound 里加：
	audio-routing = "IN1_HPHL", "HPHL_OUT",
			"IN2_HPHR", "HPHR_OUT",
			"IN3_AUX", "AUX_OUT";
- sound/soc/codecs/wcd937x.c（备份 .bak-hphmode），补丁 out/patch_hphmode.py：
  wcd937x_rx_hph_mode_put() 去掉 `if (!mode_val) mode_val = CLS_AB;`
  → 让 CLS_H_NORMAL 可真正被选中（对齐 vendor handset 默认 NORMAL）。

### 构建/刷机/重启
- build-gauguin.sh → 10:53 产出 boot.img
- scp /root/boot-apps46-audio-routing.img + /root/audio_clean_test.sh
- flash_boot_dd.sh：备份 /root/boot-sde55-backup-1219-1053.img，回读校验一致
- 重启后 10:53:50 SSH 恢复 → 内核 **#110 SMP PREEMPT Sat Dec 19 10:53:07 CST 2026**

### 干净状态测试（out/audio_clean_test.sh / audio_clean_test2.sh）
- 第一次 clean 脚本把 HPHL Switch 也关了 → 播放中 slave DP1: 120=0/130=0、master 0x1124=0x03，
  端口 1 通道使能=0（我误把 HPHL Switch 当纯耳机开关）。
  → 认识纠错：HPHL Switch 实际是 wcd937x_set_swr_port 的 SWR port1 ch0 使能，
    听筒路径 RDAC3_MUX=RX1 也要经 IN1_HPHL←port1 ch0 进数据，必须开。
- 补回 HPHL Switch=1（保持 HPHR Switch=0、耳机 RDAC/COMP 全 0、RX1/echo mux 关）后：
  播放中 slave DP1: 102=0 103=1 120=1 122=3 130=1 132=3
  master port1: 0x1124=0x1000003（EN_CHAN=1）
  codec: 3008=c1 3009=00 300a=80 300b=82 30a4=4a 3450=00 3465=03
  （ANA_HPH=0 与 NORMAL 模式相符，ANA_RX_SUPPLIES=0xc1 buck+flyback，EAR PA 开）
  aplay rc=0，dmesg 无错误。
- PDM watchdog 中断计数：播放前后 183/184/185 = 1/1/0 无增长（watchdog handler 是空函数）。

### 当前状态
- 内核 #110（含 bank 双写 + ch_mask 边界修复 + audio-routing + hph_mode NORMAL 可达）
- 设备已用 vendor handset 精确配置（单通道 ch0、CLSH 端口、NORMAL 模式）播放 440Hz 测试音
- 待用户确认这一次是否听到声音。

### 其他观察
- 10:51 左右设备 WiFi 掉线重连过一次（ath10k 重新关联 1010s），非系统卡死；串口正常。
