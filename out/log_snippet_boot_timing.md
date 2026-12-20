
### 2026-12-19 续：音量键验证通过；开机网络时序分析（回答"WiFi/移动数据为何要等几秒"）

**音量键验证 ✓**
- 用户确认"音量键正常"；volkey_test.log 事件：
  - 07:58:15-16 gpio-keys(VolumeUp) code=115 value 1/0
  - 07:58:17-18 pm8941_resin(VolumeDown) code=114 value 1/0
- 新内核 boot-apps38-volume.img（sha 72b83cf3…f430e）已刷入，重启后正常

**开机时序（本次 07:56:35 起）**
- systemd-analyze：kernel 6.274s + userspace 8.273s = 14.548s（graphical.target 8.214s）
- blame：gauguin-modem-uim 3.865s、modem-start 1.792s、NetworkManager 1.785s、phosh 1.043s
- 07:56:35 rmtfs/tqftpserv/modem-start/NM/wpa_supplicant 启动；modem-start 完成（dmesg 8.65s modem powering up → 9.76s modem up）
- 07:56:37→41 gauguin-modem-uim.service（3.865s：等 DMS→sim-power-on→读 USIM AID→change-provisioning-session）
- 07:56:41 ModemManager 启动；07:56:45 created modem0（qcom-soc）
- 07:56:48 wlan0 associated（dmesg 21.1s）+ DHCP + NM activated → **WiFi 可用**
- 07:56:51 gsm_def_char assertion；07:57:01 SUPL server timeout（~10s）；**07:58:11 assistance data types timeout（~70s）**
- 07:58:11 state unknown→disabled→enabling→registered；07:58:14 connecting；07:58:15 connected（qmapmux0.0，IPv4 10.120.10.40/28 + IPv6 + DNS）
- 07:58:18 MM：network reject indication cs-domain-not-available（呼应通话 CS 失败）

**结论（回答用户）**
- WiFi 需：rmtfs/tqftpserv → modem-start 启 ADSP/modem（wlan PD）→ tqftpserv 供 wlanmdsp.mbn → ath10k 固件（dmesg 15.5s）→ wlan0 关联（21.1s）→ DHCP
- 移动数据更慢：① UIM provisioning 3.9s（Before=ModemManager）；② MM 初始化 modem 时等 QMI 指示超时（SUPL 10s + assistance data 70s 这次；12-18 那次 10+22s）→ 再 enable/注册/连接 4s；本次 WiFi 07:56:48 → 数据 07:58:15（慢 87s）
- 优化可能：MM assistance data 等待无配置开关（需改 MM/升级）；uim 脚本轮询可优化；modem-start 正常

**本轮脚本**：boot_timing_check / boot_timing2 / boot_mm_timeline / mm_loc_help / volkey_listen.py / run_volkey_listen / deploy_volkeys / verify_volkeys / check_build_volkeys

**下一步**：按规划做"传感器"
