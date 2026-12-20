
### 2026-12-18 续9：移动网络打通！根因=缺 modem_pr（MCFG 配置）→ DeviceNotReady；补上后 5G/LTE 数据正常

**用户指令**："行，先做移动网络、USB host、通话"；此轮专注移动网络并完成。

**排查过程（apps32 稳定版上）**
- ModemManager 仍 enabling→DeviceNotReady；qmicli 确认：
  - dms-get-operating-mode: offline
  - dms-get-capabilities: Networks ''、Max TX/RX 0；dms-get-model '0'；dms-get-band-capabilities: **Bands 'none', LTE bands 'none'**
  - dms-get-activation-state: not-activated（CDMA 概念，无关）；user-lock NotSupported
- UIM：usim app ready、PIN1 disabled、provisioning session slot1 app2 正常（开机服务成功）
- rmtfs/tqftpserv/pd-mapper 都正常（ADSP sensor PD 每 40s crash 是固件内部问题，与 modem 无关）
- 无效尝试：uim-reset、unbind/bind modem（bind 后 state=offline，echo start 导致整机意外重启一次）
- **根因发现**：dms band-capabilities 全 none → modem 没有任何频段/网络能力 → 拒绝 online（DeviceNotReady）
  → 对比原厂 modem 分区（/dev/sde48，FAT16 4K 扇区，Linux 挂载不了；dump 到 WSL /home/yao14/gauguin/modem_part.img 用 python 解析）
  → 分区 image/ 下有 **modem_pr/**（mcfg 配置 14MB + so 6MB，共 258 文件 20MB）
  → 我们此前只提取了 modem.mdt + modem.b*，**没放 modem_pr**；tqftpserv 日志也报 modem_pr/... 缺失（"可选"判断错误）
  → tqftpserv translate.c 确认：请求 /readonly/firmware/modem_pr/... 映射到 /lib/firmware/qcom/modem_pr/...

**修复**
- 从 modem_part.img 用 python FAT16 解析提取 image/modem_pr → /home/yao14/gauguin/modem_pr_dump
- tar czf 上传设备解压到 /lib/firmware/qcom/modem_pr（chown root:root，20M/258 文件）
- 备份 tar 存工作区 out/modem_pr.tar.gz（2.4MB）
- **reboot 设备**（让 modem 启动时通过 tqftpserv 加载 MCFG）

**修复后实测（重启后自动全流程，无需手动干预）**
- tqftpserv 日志大量 modem_pr/mcfg/configs/... 读取请求（含 mcfg_hw/mbn_hw.dig、oem_hw.txt、Bitra/...LA/DSDS_CDMALess/mcfg_hw.mbn 成功）
- dms-get-band-capabilities: GSM/WCDMA 全频段 + LTE 1,3,5,7,8,34,38,39,40,41 + NR5G 1,3,41,78,79
- dms-get-capabilities: Networks 'cdma20001x, evdo, gsm, umts, lte, 5gnr'，Max TX 1800000 / RX 3100000
- dms-set-operating-mode=online → Successfully；Mode online
- **ModemManager 开机自动**：unknown→disabled→enabling→enabled→registered→connecting→**connected**
  - simple connect 10/10 all done；bearer1 IPv4 10.210.135.152/28 + IPv6 240e:469:250:f54f:... DNS/MTU 1410
  - 接口：qmapmux0.0@rmnet_ipa0
- mmcli -m 0：state connected、access tech lte、signal 54%、operator 46011 CHN-CT、registration home、packet service attached
- 绑定 qmapmux0.0 连通性测试（test_mobile.py）：TCP 223.5.5.5:53 CONNECTED；UDP DNS 收到 61 字节响应 ✓
- 注：访问 NAS serving-system 曾显示 registered / 5gnr（5G 注册，数据承载 LTE 也可）

**本轮新增脚本（工作区 out/）**
- modem_status_check / modem_uim_probe / modem_dms_try / modem_deep_probe / modem_fw_check / pd_mapper_check / pd_check2
- modem_start_inspect / clone_pd_mapper / pd_mapper_src_check / pd_mapper_kernel_check / pd_mapper_src2
- pd_debug_probe / qmicli_uim_help / qmicli_dms_help / modem_restart_test_device+run / modem_stop_probe
- modem_unbind_test_device+run / check_after_reboot / uim_reset_test / dms_state_reads / modem_partition_check
- modem_part_list / dump_modem_part / fat16_list.py / fat16_extract_modem_pr.py / modem_pr_inspect / tqftpserv_translate_view*
- tqftpserv_main_view / upload_modem_pr / reboot_with_modem_pr / check_modem_pr_effect / modem_online_check
- mm_diag_restart / modem_data_check / mm_state_now / test_mobile.py / run_mobile_test.sh

**注意点（持久化）**
- modem_pr 已写入设备 rootfs /lib/firmware/qcom/modem_pr（持久）。以后重建 rootfs 镜像时需包含它（源：/home/yao14/gauguin/modem_pr_dump 或 out/modem_pr.tar.gz）
- 设备此前多次重启后现在 modem 自动 online + MM 自动 connected（UIM 服务开机先建 provisioning session）
- 之前"重启 modem"实验（unbind/bind+echo start）导致系统意外重启——以后不要轻易 unbind modem

**移动网络完成；下一步：USB host、通话**
