

### 续20：麦克风 TX 深度调试（#120~#129，2026-12-19 14:00~15:05）

**本轮内核**
- #121 boot-apps57-dbgswr：qcom.c/wcd937x-sdw.c 加 SPA/SWRPE/SWRCMP/WCDHWP 调试打印（out/patch_dbg_swr2.py）。确认 TX 走完整 sdw prepare/enable；bus clash 主因：ADC3 Switch 默认 on（asound.state）→ ch_mask=3（2ch）+ port2 HCTRL=0x10(master)/0(slave) 不一致。
- #122 boot-apps58-dapmdbg：wcd937x DAPM 事件加 WCDFX 打印（out/patch_dapm_dbg.py）；证明录音期间 DAPM 正常上电（MIC BIAS3→ADC2 REQ→ADC2_MIXER→ADC2 ev=1/2），0.2s 后因 EIO 掉电（ev=8）。
- #123 boot-apps59-txmap3：`tx-port-mapping=<2 3 4 5>`（port3）+ 恢复 swr2 hstart/hstop/wl=0xff（out/patch_tx_map3.py）。2ch 时 bus clash 消失、EN_CHAN=0x3000001，但 arecord 仍 EIO（strace：READI_FRAMES=-1 EIO = ALSA wait_for_avail 超时，DSP 无数据）。
- #124 boot-apps60-txlane：port3 lane 1→0（out/patch_tx_lane0.py）→ hw_params 出现 bus clash，录音无 underflow 仍 EIO → 回退。
- #125 boot-apps61-txhctrl：port3 o1=1、hstart/hstop=0/15（master HCTRL=0xF0）+ wcd937x-sdw 写 slave HCTRL=0x0f（out/patch_tx_hctrl.py）→ 狂刷 Bus clash（Reached MAX_RETRY on alert read）→ 回退。
- #126 boot-apps62-txup：恢复 upstream swr2 + `tx-port-mapping=<1 2 3 4>` + 去掉 slave HCTRL（out/patch_tx_upstream.py）→ port2+HCTRL=0 仍 clash。
- #127 boot-apps63-txref：采用 qcm6490-idp/kodiak 的 wcd937x 参考配置（out/patch_tx_ref.py）：
  - swr2 port1: si=1,o1=1,o2=0,lane=0,hstart/hstop/wl=0xff（其余保持 upstream）；
  - `qcom,tx-port-mapping=<1 1 2 3>`（slave port2→master port1）；
  - audio-routing `"TX SWR_ADC0","ADC1_OUTPUT"`, `"TX SWR_ADC1","ADC2_OUTPUT"`；
  - 去掉 wcd937x-sdw.c hw_params CHANNELEN 双写补丁（回 upstream）；
  - sm8250.c be_hw_params_fixup 不再强制 channels=2（允许 1ch 捕获）。
  结果：无 clash、无 underflow；master 0x1124=0x3000101、slave CHANNELEN_B0=3/B1=0；DAPM 上电正常；仍 EIO。
- #128 boot-apps64-q6dbg：修 q6afe.c `q6afe_cdc_dma_port_prepare` 缺 else（out/patch_q6afe_dbg.py）+ 日志。
  日志：`Q6DMA hw id=120 rate=48000 bw=16 ch=2 mask=0x0` → `Q6DMA prep id=0xb037 ... mask cfg=0x0 dma=0x3` → `Q6PREP id=120 start_rc=0`。
  即 AFE 端口 TX_CODEC_DMA_TX_3 启动成功、mask 正确；txmacro 录音中仅 0x480(→0x24)/0x484(→0x50) 变化（TX1 DEC 上电，48kHz，未静音），0x108=2(选 ADC1)，时钟 000/004/008=1。
  仍 EIO（0.2s 超时）。
- 重要修正：`SWR read FIFO underflow` 打印的是 `SWRM_REG_CMD_FIFO_STATUS`（命令 FIFO），与音频数据无关；不能据此判断。
- 测试环境：wireplumber/pipewire 每 ~5s 打开 controlC0 周期探测（产生噪声），测试脚本用 kill -STOP/-CONT 暂停（out/tx_clean_test.sh / tx_ref_test.sh / tx_log_test.sh）。

**#129 构建中（boot-apps65-q6log）**：q6asm-dai event_handler(Q6EV)/trigger(Q6TRIG)、q6routing(Q6RT open/matrix ret)、txmacro enable_dec(TXMDEC) 加日志（out/patch_q6log.py），并把 wcd-capture codec `<&swr2 1>` 改 `<&swr2 0>`（对齐 sm8250-mtp）。目的：确认 ADSP ASM 是否回 DATA_READ_DONE、ADM matrix map 返回、txmacro DEC 事件。
