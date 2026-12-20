
### 续23：#138 结果、FP4 参考调研、#139 SSP period 修复（2026-12-19 16:05~16:40）

- #138 boot-apps74-rxhctrl：DTS swr1 port1 hstart/hstop 0x08/0x0b → 0xff/0xff（对齐 kodiak.dtsi 与 vendor rx_frame_params_default），恢复 qcom.c INVALID→HCTRL=0xF0 补丁。dmesg 确认 port1 HCTRL=0xf0、port2=0x63。跑 hp_full.sh 30s 440Hz：用户反馈「没声音」。播放中 346f INTR_STATUS_1 仍 =0x60（HPHL/HPHR PDM watchdog 触发）→ PDM 数据未流动。
- 用户提示参考 Fairphone 4（wiki.nura.eco）。调研：本地 fork-7.2（sm6350-mainline fork）的 sm7225-fairphone-fp4.dts 声卡仅 MultiMedia1/USB/QUINARY_MI2S_RX + aw882xx 功放，UCM 只有 QUIN_MI2S_RX；sm6350.dtsi 无 wcd/swr 节点，fork 驱动为标准 wcd937x/938x。结论：FP4 未启用 WCD SWR 音频，参考价值有限；同 codec 官方参考是 qcm6490-idp（wcd9370-codec + kodiak.dtsi）。
- 播放时寄存器（out/rxdiag/ 与后续 dump）：rxmacro 0x400/0x480 RX_PATH_CTL=0x24、0x440/0x4c0 DSM_CTL=0x09、0x408=0x67、0x40c/0x48c=0x8f、0x03c=0x80、0x200=1、0x108 SWR_CONTROL=1；WCD9370 340d-340f RXx_CTL=0xbc、3408=0x0b、3409=0xfb、3008=cf、3009=f8；clk_summary：lpass-rx-mclk/tx-mclk=9.6MHz，LPASS_CLK_ID_TX_CORE_MCLK/NPL=19.2MHz 已 enable（rxmacro 也用 TX_CORE_MCLK///NPL，与 sm8250.dtsi 一致；LPASS_CLK_ID_RX_CORE_MCLK count=0）。
- 新发现（vendor swr-mstr-ctrl.c 对照）：
  - vendor swrm_slvdev_datapath_control(enable) 写 FRAME_CTRL：row=50、col=16（bus_clk 非 LP 时），**ssp_period = (bus_clk*2)/(row*col*frame_sync=4000) = 6 → SSP_PERIOD 字段写 5**，bus_clk_div_factor=0；RX master 还有 qcom,disable-div2-clk-switch=1（不写 HOST_CLK_DIV2_CTL）。
  - mainline 上游 & 本机历史补丁：qcom_swrm_init 从不写 SSP 字段（0）/#132 起硬编码 qcom_swrm_ssp_period() return 1 → FRAME_CTRL val=0x0f（50x16, SSP=0）。与 vendor 的 0x0005000f 差 SSP 字段。
  - vendor 宏确认：SWR_ROW_48=0/ROW_50=1/ROW_64=3、SWR_MAX_COL=7（=16 列），与 mainline sdw_rows/cols 索引一致。
- #139 boot-apps75-ssp6（out/patch_ssp6.py）：qcom_swrm_ssp_period() 改为 vendor 公式（9600000*2/(row*col*4000)=6）。编译刷机测试 RX/TX。
