
### 续25：#140 回滚与组合验证、sm8250-mtp 对照（2026-12-19 16:43~16:55）

- #140 boot-apps76-sspback：回滚 ssp=6（qcom_swrm_ssp_period 回 return 1，= #138 SWR 配置）。
- #140 上 rx_testC（NORMAL_DSM_OUT + CLS_H_NORMAL）：WCD9370 未上电（3008=00/3009=0c），aplay pcm_write EIO —— DAPM 路径在 NORMAL 组合下不导通（HPHL_OUT 只在 CLSH_DSM_OUT 通），此组合不可行。
- 回到 ULP 组合（CLS_H_ULP + CLSH_DSM_OUT）并试禁用 CLSH 端口（CLSH PA Switch=0 → WCDHWP active_ports=1 仅 port1 ch_mask=0x3）：上电正常、RUNNING 稳定，但 346f 仍=0x60（PDM watchdog 持续触发）→ 无声。CLSH 端口不是关键。
- 关键对照：sm8250-mtp.dts（wcd9380 + q6dsp 旧架构，upstream 参考）：
  - wcd-playback link: `<&wcd938x 0>, <&swr1 0>, <&rxmacro 0>`；wcd-capture: `<&wcd938x 1>, <&swr2 0>, <&txmacro 0>` —— **swr2 应为 dai 0**，我们 DTS 是 `<&swr2 1>`（历史改动，待改回）。
  - swr1 的 slave 只有 `qcom,rx-port-mapping = <1 2 3 4 5>`（无 qcom,rx-channel-mapping）；
  - swr2 的 slave `qcom,tx-port-mapping = <2 3 4 5>`（wcd9380）。
- 对比 wcd938x-sdw.c 与 wcd937x-sdw.c：sdw hw_params 逻辑一致（ch_count 起始 1、bps=1 等）；core 对 SDW_DPN_SIMPLE 端口跳过 slave HCTRL/SampleCtrl2/BlockCtrl3 写入，但 wcd938x 同为 SIMPLE（同样行为）→ 非根因。
- wcd937x get_channel_map 返回 master_channel_map（rx-channel-mapping 填充），set_channel_map 无消费者（sdw.c set_channel_map 对 wcd937x/swr/rxmacro 均 ENOTSUPP）→ channel_map 基本 no-op。
- sm8250.c machine driver：已含 "xiaomi,gauguin-sndcard"（.data="sm7225"）；qcom_snd_sdw_startup 用 cpu_dai->name 分配 sruntime；prepare 调 sdw_prepare_stream+sdw_enable_stream。
- 当前状态：ULP 组合下 WCD9370 完整上电（3008=cf,3009=f8,30d3/30d6=b4,3408=0b,3409=fb）、SWR1 master/slave 端口配置+CHANNELEN 全部写入且活动 bank 可见、ADSP 播放流 RUNNING 30s 正常；但 WCD9370 346f INTR_STATUS_1=0x60（HPHL/HPHR PDM watchdog 持续触发）→ 数据未进入 WCD9370 数字域。静态代码/DTS/寄存器对比已基本穷尽。
- 下一步建议：切回 vendor/Android（或 LOS 4.19）在正常出声下抓 WCD9370 与 SWR1 寄存器作对照（最可能一次定位），或继续主线盲试。
