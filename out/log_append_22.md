
### 续22：RX 无声根因排查（2026-12-19 16:05 起）

- 用户反馈：hp_full.sh 播 440Hz 时「刚开始的时候有一下，但也可能是没插好的杂音」→ 耳机仍无声。
- 播放中寄存器抓取（保存 out/rxdiag/：wcd/rxmacro/swr1/slv 的 idle 与 play）：
  - WCD9370 play 变化：3008 ANA_RX_SUPPLIES=cf、3009 ANA_HPH=f8、300a ANA_EAR=80、300b=82、3098=1c、30a4=4a、30a8=8f、30af=b0、3133/3136 RDAC_HD2=82、3408 ANA_CLK=03、3409 DIG_CLK=6b、3465/3466 PDM_WD_CTL=13、346c INTR_MASK_1=9f、346f INTR_STATUS_1=60（HPHL/HPHR PDM watchdog 触发→PDM 输入未活动）；30d3/30d6 HPH_L/R_EN=b4、3008/3009/3408/3409 等上电序列与 vendor 一致。
  - rxmacro play 变化：0x03c=0x80、0x200=1、0x400/0x480 RX_PATH_CTL=0x24、0x408=0x67、0x40c/0x48c=0x8f、0x440/0x4c0 DSM_CTL=0x09 → RX0/RX1/DSM 已上电。
  - SWR1 master：0x1124=0x3000003（port1 EN_CHAN=0x3）、0x1224=0x100001f（port2 ch0）；SWRTP 日志 port1 HCTRL=0xb8(port2=0x63)；slave DP1 CHANNELEN(0x120)=0x3、DP2(0x220)=0x1 已使能（Bank0）；slave 端口参数均写入。
  - 播放期 SWR1 有 4 次 "SWR read FIFO underflow"（起播与停播瞬间各 4 次，中途无）；ADSP 正常（Q6EV 0x1009 每~130ms）。
- **重大发现（对照 vendor + mainline kodiak/qcm6490-idp[wcd9370]）**：
  - vendor gauguin overlay：swr1 port mapping HPH_L/HPH_R→port1、CLSH→port2（与本机 DTS 一致）；vendor `kona-port-config.h` rx_frame_params_default：port1 {si=3,o1=0,o2=0,hstart=0xFF,hstop=0xFF,wl=1,...}（hstart/hstop 无效→master HCTRL 写默认 0xF0 全窗口），port2 {si=31,hstart=3,hstop=6,wl=7,...}。
  - mainline kodiak.dtsi swr0（wcd9370 参考）：ports-hstart=<0xff 0x03 0xff 0xff 0xff>、ports-hstop=<0xff 0x06 ...>（port1 无效）；sm8250.dtsi 同为 0xff。
  - 本机 DTS 历史上把 swr1 port1 hstart/hstop 改成 0x08/0x0b → **HCTRL 写成 0xb8（窗口仅 slot8..11），与 vendor/kodiak 的 0xF0（全窗口 0..15）不符，最可能是 RX 无声根因**。
  - #137 已撤销 F0 补丁；mainline qcom.c 在 pcfg INVALID 时因 transport_params 初值 0 会误写 HCTRL=0x00（除非 F0 补丁在）→ 必须同时恢复 F0 补丁。
- 修复（#138，out/patch_rx_hstart.py + 重跑 out/patch_hctrl_f0.py）：DTS swr1 port1 hstart/hstop 恢复 0xff/0xff；qcom.c 恢复 INVALID→HCTRL=0xF0 补丁。编译刷机后重测 RX 播放。
