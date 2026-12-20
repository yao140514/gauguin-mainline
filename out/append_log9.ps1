$log = 'C:\Users\yao14\Documents\Trae-CN\temp_20261204_01\CONVERSATION_LOG.md'
$text = @'

---

## 续9：声音调试——用户反馈"没声音"后的深度排查（2026-12-19 10:0x ~ 10:4x）

### 用户输入
- "没声音"（在 CLSH PA Switch 测试之后再次确认无声）

### 本轮结论摘要
经 20+ 轮寄存器/源码对照，DSP、SoundWire、codec 三层的软件配置**全部正确**，
但声音仍然完全没有；唯一确证的缺失项是 mainline 缺少 vendor 的
`swrm_slvdev_datapath_control`（播放时动态重算并写 master 的 FRAME_CTRL 帧形状），
以及 mainline 不支持 vendor 私有的 `qcom,mipi-sdw-block-packing-mode`。

### 执行的指令与结果（按时间顺序）

1. 查主控 SWR 端口配置默认值
   - `grep ports-sinterval-low|word-length|lane-control drivers/soundwire/qcom.c`
   - 结论：ports-offset1/offset2/sinterval-low/block-pack-mode 为必需属性，
     hstart/hstop/word-length/block-group-count/lane-control 为可选。

2. 查 vendor DTS 的 swr1/swr2（/home/yao14/gauguin/tmp/lagoon-audio-overlay.dtsi 第 1-140 行）
   - swr1: qcom,swr-port-mapping = <1 HPH_L 0x1>,<1 HPH_R 0x2>,<2 CLSH 0x1>,...
     另有 `qcom,disable-div2-clk-switch = <1>`、`qcom,mipi-sdw-block-packing-mode = <1>`。
   - swr2: port1 为 PCM_OUT1 0xF。

3. 对照供电（关键，已排除）
   - vendor wcd937x: cdc-vdd-rxtx = L11A(1.8V)、cdc-vddio = L11A(1.8V)、
     cdc-vdd-buck = L14A(1.8V)、cdc-vdd-mic-bias = BOB(3.296V)；
     micbias1~4 = 1800mV；**没有 vdd-px**。
   - mainline: vdd-buck=l14a、vdd-rxtx=l11a、vdd-px=l11a、vdd-mic-bias=bob；
     wcd937x_supplies[] = {"vdd-rxtx","vdd-px","vdd-mic-bias","vdd-buck"}，
     用 devm_regulator_bulk_get_enable 全部使能。
   - 结论：mainline 的 vdd-px 对应 vendor 的 vddio，同一路 L11A 1.8V，映射正确。排除。

4. TX 录制自检（失败，不能作判据）
   - 控件名：TX DEC1 MUX / TX SMIC MUX1 / TX_AIF1_CAP Mixer DEC1 / ADC2_MIXER / ADC2 MUX
   - 结果：arecord 报 `pcm_read: 输入/输出错误`；dmesg:
     `qcom-q6adm aprsvc cmd = 0x10325 return error = 0x2`、
     `q6routing DSP returned error[2]`。
   - 结论：TX 的 BE(TX_CODEC_DMA_TX_3) 在 DSP 侧配置失败，与 RX 播放路径不同，暂不处理。

5. 播放中读 codec 寄存器（regmap: sdw:3:0:0217:010a:00:3-wcd937x_csr）
   - 3001=80 3008=c1 3009=f4 300a=80 300b=82 30a4=4a
   - 340d=bc 340e=bc 340f=bc 344e=0c 344f=00 3450=00 3451=00 3465=03 34c0=04
   - 解读：0x3008 ANA_RX_SUPPLIES=0xc1（RX 供电已开，bit0=1）；
     0x3009 ANA_HPH=0xf4（bit7 HPH_L_EN=1）；0x300a ANA_EAR=0x80（EAR_EN=1）；
     0x3450 CDC_EAR_PATH_CTL=0（bit0=0 表示选 RX1，符合 RDAC3_MUX=RX1）；
     0x3465 PDM_WD_CTL0=0x03（EAR 的 PDM 看门狗已开，说明走 EAR 而非 AUX）。
   - 结论：模拟使能位全部正确。

6. slave 绑定确认（dmesg）
   - `bound sdw:2:0:0217:010a:00:4`（swr1 = RX slave）
   - `bound sdw:3:0:0217:010a:00:3`（swr2 = TX slave）
   - 两个 slave 都正常 probe。

7. 播放中 slave 数据端口寄存器（master-2-0/sdw:2:0:0217:010a:00:4/registers）
   - 100=0 101=0 102=0 103=1（DP1: PortCtrl=0、PortConfig=1 简化端口）
   - 120=3 122=3 128=1（CHANNELEN_B0=0b11，ch0+ch1 已使能）
   - DP0 段全 0，SCP 41=7 45=8 46=1（slave 在线）

8. 播放中 master 端口寄存器（master-2-0/qualcomm-sdw/qualcomm-registers）
   - 0x1124 = 0x3000003（port1：高字节 0x03 = 通道掩码 ch0+ch1；低字节 0x03）
   - 0x1224 = 0x100001f（port2 CLSH）
   - 0x101c = 0x0f（FRAME_CTRL bank0 → COL_CTRL=7、ROW_CTRL=1 即 16 列 / 48 行，标准值）
   - 结论：master 侧双通道配置正确。

9. 中断计数对照（判据无效）
   - 播放 3 秒前后 soundwire 中断 55→57，WCD937x 中断不变。
   - 结论：Qualcomm SWR 的音频传输由硬件自动完成、不发中断，不能据此判断有无数据。

10. 源码对照（mainline vs vendor）
   - mainline wcd937x_rx_clk_enable 与 vendor 完全等价（DIG_CLK bit3 / ANA_CLK bit0 /
     RX_SUPPLIES bit0 / RX0-2_CTL bit6 清零 / ANA_CLK bit1）。
   - mainline ear_dac_event、hphl_dac_event 与 vendor 基本一致（HPH_GAIN_CTL bit2、
     DIG_CLK_CTL bit0、RDAC_HD2、COMP_CTL、FLYBACK_EN、wcd_clsh_ctrl_set_state）。
   - WCD938x 的 wcd938x_dpn_prop 与 wcd937x_dpn_prop 一样都是 SDW_DPN_SIMPLE，
     所以 0x103=1 是声明使然、非 bug。
   - q6afe.c:1702 `if (!cfg->active_channels_mask) dma_cfg->active_channels_mask =
     (1 << num_channels) - 1;` → 自动填 0x3，排除。
   - 端口参数与 sm8250.dtsi 的 swr1（WCD938x 参考）逐项一致，排除。
   - mainline 完全不支持 `qcom,mipi-sdw-block-packing-mode`（vendor 私有），
     但支持 `qcom,ports-block-pack-mode`（我们与参考一样用 0xff 默认），影响未定。

11. debugfs 旁路写寄存器（失败）
   - 依次写 command/command_type/start_address/num_bytes/go，go 报 I/O error，
     dmesg `firmware  not found`（文件名为空），接口不可用，放弃。

### 关键发现（本轮最重要的两点）
- vendor 的 `swrm_slvdev_datapath_control`（/home/yao14/gauguin/src/techpack/audio/soc/swr-mstr-ctrl.c:1445）
  在每次 enable 时会依据当前音频流重算并写入 master 的
  `SWRM_MCP_FRAME_CTRL_BANK`（ROW_CTRL / COL_CTRL / CLK_DIV_VALUE / SSP_PERIOD）。
  mainline 只在 probe 时按 DTS 默认值写一次（qcom.c:884-889、1019-1026），播放时不重算。
- mainline 无 `qcom,mipi-sdw-block-packing-mode` 支持。

### 当前状态
- 内核仍为 #108（含 wcd937x-sdw.c ch_mask 边界修复 + DTS v4 full codec，无 echo）。
- 设备在线（192.168.0.56），声卡 card0 X5G，播放 aplay rc=0、hw_ptr 正常推进。
- 用户侧听感：耳机与听筒均无任何声音。

### 下一步计划
1. 移植 vendor 的 `swrm_slvdev_datapath_control` 逻辑到 mainline
   drivers/soundwire/qcom.c（播放前按采样率/声道重算帧形状）。
2. 或先做零成本对照实验：耳机路径改用 `RX HPH Mode = CLS_AB`（绕开 Class-H
   charge pump），判断是否为 Class-H 供电问题。
3. 每轮继续备份后追加本日志。
'@
Add-Content -Path $log -Value $text -Encoding utf8
(Get-Item $log).Length
