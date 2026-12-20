
### 2026-12-19 续5：声音 —— 现代环境重测 codec：v4 稳定不再复位/高负载；播放通路已打通到 DAPM/codec，DSP 不发 WRITE_DONE（待修 wcd937x DAPM 连接）

**关键发现：之前 codec 的 43s 硬复位/高负载是"ADSP 每 40s 崩溃"旧环境造成**
- 传感器修复后 ADSP 稳定（crash=0），重测 variant-b（apps40，va/rx/tx 宏 + swr，无 wcd）：load 0.5 正常（此前 18-31）→ 高负载根因=ADSP 崩溃重启叠加
- full v4（apps41-audio-v4.img，sha256 `fd25cadd1a092e88d829115e79b3128854bd58b5fa9f5aceb3b297a4b9ae7aa9`，DTS=当前 stable + codec v3+v4 full）：
  uptime 连续 >3min（跨过 43s），load 0.15，无硬复位 → 之前硬复位同样来自 ADSP 崩溃环境
- 加了自动回滚保险：/root/audio_guard.sh + audio-guard.service（.audio_guard/.audio_boots 计数≥2 则 dd 回 stable boot-apps39-fastrpc.img）；v4 稳定后已写 .audio_alive、删 .audio_guard、disable 服务
- 之前构建/部署用的脚本：out/make_variant_b2.py、audio_prep_varb.sh、audio_prep_v4.sh、build_audio_varb.sh、deploy_audio_varb.sh、deploy_audio_v4.sh、watch_audio_v4.sh、audio_v4_alive.sh
- 设备上 audiodiag.service 仍在（/root/audiodiag.py 记录 load/irq/sysrq，270s 后自退；可后续禁用）

**v4 音频栈现状（声卡 card0 X5G）**
- dmesg：rx_macro/tx_macro/va_macro 探测；swr1/swr2 qcom-soundwire 探测（"din-ports mismatch" 警告，非致命）；`wcd937x_codec audio-codec-0: bound sdw:2:0:0217:010a:00:4 / sdw:3:0:0217:010a:00:3`；Headset Jack、USB Offload Jack input 出现
- 声卡：pcmC0D0p/c (MultiMedia1)，DPCM 结构由 qcom_snd_parse_of 自动判定（无 codec 子节点=FE dynamic；带 codec+platform=BE no_pcm），FE=MM1，BE=WCD Playback/WCD Capture/USB
- mixer 路由（手动）：`RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1`=on；`RDAC3_MUX`=RX1；`EAR_RDAC Switch`=on
- 播放时 DAPM：EAR、EAR PGA、EAR_RDAC、RDAC3、RDAC3_MUX、RX1、IN1_HPHL、CLS_H_PORT 全 On（听筒路径已上电）；
  **"WCD AIF Playback" widget = Off in 0 out 0**（未与 RX1 连接）

**播放卡点定位（kprobe/ftrace，不改内核）**
- 短 1s wav + 大 buffer 可 rc=0（写满即返回）；长 wav（6s /tmp/long.wav）aplay EIO
- EIO 来源：ALSA wait_for_avail 超时（wait_time = buffer_size*1100/rate ms；pcm_lib.c:2027）
- kprobe trace（uptime 秒）：
  - 69.666 trigger START(cmd=1) → hwp(q6asm_get_hw_pointer) ret=0
  - 70.468 trigger STOP(cmd=0)（aplay 已失败 0.8s）→ 70.475 起 kworker 一次性调用 8× snd_pcm_period_elapsed
  - 说明：播放期间 DSP 不回 WRITE_DONE，直到 STOP 后才 flush 出 8 个 elapsed（此时已非 RUNNING，不更新 hw_ptr）
- 其他 kprobe：q6routing_stream_open ret=0；q6adm_matrix_map ret=249（正数=wait_event_timeout 剩余 jiffies=成功）；q6asm_write_async ×4 ret=0；q6asm_run_nowait ret=0
- BE 侧：q6afe_dai_prepare / q6afe_cdc_dma_port_prepare / q6afe_port_start 都在播放开始调用；q6afe_dai_shutdown 0.83s 后（aplay 失败）
- hw buffer 上限小：aplay --buffer-time=2700000 实际 buffer_size=34560 frames、period 4320（0.72s）；--buffer-size=524288 被拒（set_params 失败）；wait 时间不够长（720ms*1.1=792ms vs DSP 延迟~810ms）
- wcd937x 驱动差异：wcd937x.c 的 wcd937x_audio_map **没有 AIF/Playback → RX1/RX2/RX3 的 DAPM route**，也没有 wcd938x.c 的 `SND_SOC_DAPM_SUPPLY("RXCLK", ..., wcd938x_codec_enable_rxclk)` + `{"RX1", NULL, "RXCLK"}`/RX2/RX3 路由；疑似上游 wcd937x playback 支持缺失/不完整
- 参考 wcd938x.c 行：2842 RXCLK supply、2930/2940/2949 RXn→RXCLK route；3303 stream_name "WCD AIF1 Playback"（wcd937x 为 "WCD AIF Playback"，2731）

**下一步（声音续）**
1. 给 wcd937x.c 补 DAPM：仿 wcd938x 加 RXCLK supply（含 enable_rxclk 事件，读 wcd937x 寄存器实现）或最小化先加 {"RX1", NULL, "WCD AIF Playback"} 等 route 试验；重编内核（build_audio_varb.sh 流程，当前树 DTS 已是 v4 full）
2. 再测 aplay 长音频（听筒）；测 capture（wav 录音）
3. 配 UCM / PipeWire 默认参数（buffer/period）
4. 之后：通话/指纹/NFC/摄像头/剩余硬件/优化/发布 github/UEFI/Android
