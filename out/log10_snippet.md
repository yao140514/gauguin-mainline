
### 续10：根因确认与修复（10:30-10:35）——SWR bank1 通道使能为 0

**决定性证据（播放中对比主控与 slave）**

| 寄存器 | bank0 | bank1 |
|---|---|---|
| master FRAME_CTRL | 0x101c=0x0f | 0x105c=0x0f |
| slave DP1 CHANNELEN | 0x120=3 | **0x130=0（异常）** |
| slave DP1 SAMPLECTRL1 | 0x122=3 | 0x132=3 |

主控两个 bank 都配置了帧形状并在两者间乒乓切换；
slave 只有 bank0 的通道使能是 3，bank1 是 0。
主控切到 bank1 时，所有播放数据被 slave 丢弃 → 所有寄存器"看着对"但绝对静音。

**为什么 mainline 会这样**
vendor 在 swrm_slvdev_datapath_control() 里调用 swrm_copy_data_port_config(master, inactive_bank)，
把端口配置（含 CHANNELEN）复制到另一个 bank。
mainline 的 sdw core 只在 sdw_bank_switch 时写当前 bank 的 CHANNELEN（stream.c:329-331），
不复制另一 bank，因此出现 bank1=0。

**修复**
文件：sound/soc/codecs/wcd937x-sdw.c
备份：wcd937x-sdw.c.bak-bank
补丁脚本：out/patch_bank_copy.py
改动：wcd937x_sdw_hw_params() 中 sdw_stream_add_slave() 成功后，
对每个 active port 把 ch_mask 同时写入 SDW_DPN_CHANNELEN_B0 与 _B1。
（对齐 vendor swrm_copy_data_port_config 的行为）

**构建与刷机**
- wsl bash /home/yao14/gauguin/scripts/build-gauguin.sh → boot.img 49872896 B（10:33）
- scp 到 /root/boot-apps45-audio-bank.img
- flash_boot_dd.sh：备份 /root/boot-sde55-backup-1219-1033.img，
  写入后回读校验 sha256 一致（23f92023...86cc）
- 重启后 10:33:59 SSH 恢复，内核 **#109 SMP PREEMPT Sat Dec 19 10:33:23 CST 2026**

**验证（out/audio_bank_verify2.sh）**
- 设备重启导致 /tmp/t6.wav 丢失，改用 python3 现场生成 /tmp/t8.wav（440Hz 双声道 48k 8s）
- 播放中读 slave：
  120=3 / 122=3 / **130=3** / 132=3
- 结论：bank1 的 CHANNELEN 已由 0 变为 3，修复生效，与 vendor 行为一致。
- aplay 正常播完无 EIO。

**待用户确认**：本次听筒是否有声音。
若仍无声，下一步方向：SWR slave 的 DP1 PortCtrl(0x102)=0（flow_mode=0）、
以及 mainline 无 qcom,mipi-sdw-block-packing-mode 支持。
