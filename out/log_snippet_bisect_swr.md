
### 2026-12-18 续8：variant B（macros+swr）测试完成 → 硬复位与 wcd937x 相关、高负载与宏相关 → 用户要求回退并成功恢复 apps32

**variant B 上传与刷写（boot-apps37-swr.img，sha 1dda131c…e166）**
- WSL scp 上传（设备空闲时成功，50MB），sha256 校验一致
- 21:52:52 dd 刷入 + reboot（先备份 boot → /root/boot-sde55-backup-1218-2152.img）

**测试结果（关键二分结论）**
- 观察 130s：uptime 连续增长 22.9 → 95.6s（跨过 43s 点，**不再硬复位**）✓
- 但 load 持续上升：0.86 → 1.59 → 4.32 → 8.55（uptime 95s），之后串口读到 **18.29** 且 ssh 命令执行极慢（`date` 都回不来）、串口 shell 的 ps 卡死
- 高负载症状与 apps36（macros_only）一致
- 结论：
  - **~43s 黑屏硬复位 ↔ wcd937x（codec/链路）相关**（variant B 去掉了 wcd937x 就不复位）
  - **高负载 ↔ macros/swr 相关**（apps36 和 apps37 都有；具体是 3 宏还是 swr 未进一步细分）
- 当时未等到诊断输出就高负载卡住；诊断脚本 bisect_swr_diag.sh 超时

**回退过程**
- 用户指令："回退稳定版继续"
- 22:00:16 尝试 ssh 直接 flash → 高负载下 ssh 连上也要几分钟无回显，失败；停掉
- 请用户长按电源键强制重启
- 22:04:45 用户重启后早期窗口脚本 rollback_early_window.sh 捕捉到 ssh（1s 轮询 ConnectTimeout=2）：
  - 备份 boot → /root/boot-sde55-backup-1218-2203.img（sha 2792b5e8…）
  - 写入 /root/boot-apps32-sound2.img，回读校验 sha256 = bb266cab…f722 ✓
  - 22:04:47 FLASH_OK 发出 reboot
- 22:03:27 验证（uptime 0 min，load 0.52，card0 [X5G] 在，无 pipewire mask 残留）✓

**本轮新增脚本（工作区 out/）**
- bisect_swr_step1.sh / bisect_swr_upload.sh / bisect_swr_flash.sh / bisect_swr_watch.sh / bisect_swr_diag.sh
- ssh_probe_verbose.sh / rollback_apps32_now.sh / rollback_apps32_bg.sh / rollback_early_window.sh / verify_apps32.sh
- 注意：重启后早期窗口只有几十秒～~2 分钟（load 上升前），必须用 1s 轮询的 ssh 捕捉脚本立即刷写

**当前状态**
- 设备 = apps32（sha bb266cab…f722）稳定，load 正常，声卡 X5G 在，无 mask 残留
- 音频待办：细分高负载元凶（macros 还是 swr；可试 swr_only 或单宏），查 q6afe Unknown cmd 0x100f6 / clock 等线索
- 移动网络 DeviceNotReady 未解；之后 routing mixer (amixer/UCM) 才能出声
