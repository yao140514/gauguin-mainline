# TX（麦克风采集）与通话可行性调研记录（子任务日志）

日期：2026-12-19
范围：只读调研，未修改 /home/yao14/gauguin/linux-7.3.7 下任何源码，未刷机/未 reboot；设备侧仅做 amixer/arecord/dmesg/debugfs 探测并恢复原始 mixer 状态。

## 1. 静态代码核对（WSL 内只读）
- `sound/soc/qcom/qdsp6/q6adm.c`:
  - L24-35: `ADM_CMD_DEVICE_OPEN_V5=0x10326`, `ADM_CMDRSP_DEVICE_OPEN_V5=0x10329`, `ADM_CMD_MATRIX_MAP_ROUTINGS_V5=0x10325`, `ADM_MATRIX_ID_AUDIO_RX=0`, `ADM_MATRIX_ID_AUDIO_TX=1`
  - L216: 回调打印 `cmd = 0x%x return error = 0x%x`
  - L457-549: `q6adm_matrix_map()`，L488-498 依据 `path` 填 matrix_id，L540 打印 `DSP returned error[%d]`
  - `q6dsp-errno.h` L12: `ADSP_EBADPARAM = 0x00000002`
- `sound/soc/qcom/qdsp6/q6routing.c`:
  - L29-53 `Q6ROUTING_RX_MIXERS`；L55 RX DAPM route；L66 TX DAPM route；L128 `TX_CODEC_DMA_TX_3` route；L139 `Q6ROUTING_TX_MIXERS`
  - L761-762 `mmul1_mixer_controls[] = Q6ROUTING_TX_MIXERS(MSM_FRONTEND_DAI_MULTIMEDIA1)`；L1010 `SND_SOC_DAPM_MIXER("MultiMedia1 Mixer")`；L1110/L1119 routes
  - L354-368 `struct session_data` 只有单个 `int port_id`
  - L388-452 `q6routing_stream_open()`：L410 用 `routing_data->port_data[session->port_id]`；L445 调用 `q6adm_matrix_map()` 但忽略返回值
  - L496-545 `msm_routing_get/put_audio_mixer()`：L526 `sessions[session_id]`，`session->port_id = mc->reg`
  - L1129-1165 `routing_hw_params()`：将 `port_data[be_id]` 填为 `ADM_PATH_PLAYBACK`/`ADM_PATH_LIVE_REC`
- `sound/soc/qcom/qdsp6/q6asm-dai.c`: L204 prepare、L271/L279 错误打印、L338 trigger、L369 open、L460 close
- `sound/soc/qcom/qdsp6/q6asm.c`: L823 `q6asm_get_session_id()`、L851 `"Audio Client already active"`、L1447-1490 `__q6asm_open_read()`
- `sound/soc/qcom/qdsp6/q6afe.c`: L675-680 `struct afe_port_map {port_id, token, is_rx, is_dig_pcm}`；L934-935 `TX_CODEC_DMA_TX_3` → {0xB037,120,0,1}；L1691-1704 `q6afe_cdc_dma_port_prepare()`（active_channels_mask 仅在 cfg 为 0 时赋值）
- `sound/soc/qcom/qdsp6/q6dsp-lpass-ports.c`: L668 `Q6AFE_CDC_DMA_TX_DAI(TX_CODEC_DMA_TX_3)`
- `sound/soc/codecs/wcd937x.c`: L2043-2091 snd_controls（"ADC2 Switch" 走 `wcd937x_set_swr_port`）；L2360 等 DAPM；L1202-1222 `wcd937x_connect_port()`
- `sound/soc/codecs/wcd937x-sdw.c`: L34-44 tx ch_info（ADC2/ADC3 均 BIT(0)）；L1001-1060 解析 `qcom,tx-port-mapping` / `qcom,tx-channel-mapping`
- `sound/soc/codecs/lpass-tx-macro.c`: L1643-1672 v9 SMIC mux 文本；L1700-1742 TX SWR 输入与路由；L1125 hw_params
- DTS `sm7225-xiaomi-gauguin.dts`（mtime 13:34，978 行）：L667-669 audio-routing 只有 RX；L671-677 mm1-dai-link；L697-707 q6asmdai dai@0..2；L817-831 txmacro；L864-893 swr2/wcd937x_tx（L890 tx-port-mapping `<1 1 2 3>`，L891 12 个 channel 值）；L897-913 wcd9370；L916-948 wcd-playback/wcd-capture DAI link（L933-947 WCD Capture）
- vendor 参考：`/home/yao14/gauguin/tmp/gauguin-audio-overlay.dtsi` L44-60（audio-routing：AMIC1/2/3↔MIC BIAS1/2/3，TX SWR_ADC0←ADC1_OUTPUT、TX SWR_ADC2←ADC2_OUTPUT、TX SWR_ADC3←ADC3_OUTPUT，DMIC GPIO disabled）；`lagoon-audio-overlay.dtsi` L49-54 swr2 port-mapping（port2=ADC1/ADC2，port3=ADC3/ADC4，port4/5=DMIC）；L245-249 wcd937x `qcom,tx_swr_ch_map`（ADC2 0x1，ADC3 0x2）；`mixer_paths_lagoonqrd.xml` L3621-3632 handset-mic。

## 2. 设备实测（#116/#117/#118，期间设备被外部多次重启）
脚本：out/tx_fresh1.sh、out/tx_repro_rxlast.sh、out/tx_dapm5.sh、out/tx_swrport1.sh、out/tx_final_probe.sh、out/tx_restore1.sh 等。

- 仅 TX mixer 开（先关 RX mixer）：`amixer cset name='RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 0; ...; cset name='MultiMedia1 Mixer TX_CODEC_DMA_TX_3' 1` → arecord 不再报 0x10325，但 `pcm_read EIO`，无新 dmesg。
- 先 TX mixer on 再 RX mixer on（模拟 asound.state 恢复顺序）：立即复现
  `[170.230068] qcom-q6adm aprsvc:service:4:8: cmd = 0x10325 return error = 0x2`
  `[170.230425] q6routing ...: DSP returned error[2]`
- 运行态 DAPM（tx_dapm5.sh）：txmacro TX_AIF1 CAP/CAP Mixer/TX DEC1 MUX/TX SMIC MUX1/TX SWR_ADC2 全部 On；codec ADC2/ADC2 MUX/ADC2_MIXER/ADC2_OUTPUT On；`MIC BIAS2/3 Off`；`WCD AIF Capture Off(stream active)`；routing MultiMedia1 Mixer On；afe-dai TX_CODEC_DMA_TX_3 On。
- 额外设置 `ADC2 Switch=1` 后：SWR2 主控才编程，但 dmesg：
  `SWRTP port=1 ... pcfg{hs=255,he=255,si=255,o1=255,o2=255,wl=255} params{hs=0,he=0}`
  `SWRTP-HCTRL port=1 ... value=0x0`
  `wcd9370-codec ...: Bus clash detected`
- 已恢复：`ADC2 Switch=0`、`MultiMedia1 Mixer TX_CODEC_DMA_TX_3=0`、`RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1=1`。

## 3. 通话/voice 证据
- 运行内核 #118 `/proc/kallsyms` 无 q6voice/voc_/msm_pcm_voice/q6cvp/q6cvs/voice_mhi 符号（仅无关 m_voc_groups 等）。
- APR 服务仅 service:4:3/4/7/8（CORE/AFE/ASM/ADM），无 CVS/CVP/MVM/VS。
- `sound/soc/qcom/qdsp6/` 无 q6voice/voice DAI；mainline 全树 grep q6voice|q6cvp|q6cvs|voice_mhi|msm-pcm-voice 无命中。
- 设备：remoteproc0=adsp running qcom/adsp.mdt，remoteproc1=modem running qcom/modem.mdt；IPA 已起；ModemManager 看到 Modem/0，mmcli：CHN-CT 注册 home，packet attached，LTE/5G，voice-status `emergency only: no`。
- vendor 侧：`techpack/audio/dsp/q6voice.c` 10214 行；`apr_register("ADSP","MVM"/"CVS"/"CVP")`（q6voice.c L637/650/664）；`msm-pcm-voice-v2.c`（878 行）、`msm-pcm-host-voice-v2.c`（1555 行）、`msm-pcm-voip-v2.c`（1734 行）、`voice_mhi.c`；vendor DTS `lagoon-audio.dtsi` L83/L96-98、`msm-audio-lpass.dtsi` L384-403 incall DAIs；`mixer_paths_lagoonqrd.xml` L2272-2274 "MultiMedia9 Mixer VOC_REC_UL" 等。
- 结论：主线上 modem/QMI 控制面可用，但 ADSP 语音服务与通话音频通路（CS/VoLTE/IMS 均需要）完全缺失，不能直接做原生通话；需移植 vendor q6voice/CVS/CVP 语音栈，工作量大。
