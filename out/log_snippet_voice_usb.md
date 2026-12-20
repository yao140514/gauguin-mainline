
### 2026-12-18 续10：USB host 验证通过；"通话"探索——ModemManager 语音接口可用但 QMI dial 被拒（InvalidArgument），系 VoLTE/IMS 缺位

**USB host**
- 当前设备默认 device 模式（role=device，otg-vbus disabled，gadget 串口/RNDIS 活跃）
- 执行 `/usr/local/sbin/usb-host.sh on` 成功：
  - role=host，otg vbus=state enabled（5V 输出）
  - dmesg：xhci-hcd.0.0auto 注册（usb1/usb2，xHCI 1.10，Host supports USB 3.0 SuperSpeed）
  - /sys/bus/usb/devices 只有 root hub（1-0:1.0, 2-0:1.0）→ 目前没插外设
  - 注意：host 模式下 USB gadget（ttyGS0 串口/usb0/usb1 RNDIS）不可用；`usb-host.sh off` 切回 device
  - 待用户插入 U 盘/键鼠验证枚举

**通话探索（"通话"任务）**
- ModemManager 1.23.4 暴露 Voice 接口（org.freedesktop.ModemManager1.Modem.Voice）；mmcli --voice-* / --help-call 可用
- `mmcli -m 0 --voice-status`：emergency only: no
- 创建并拨号：
  - `mmcli -m 0 --voice-create-call="number=10000"` → Call/0 outgoing (unknown) ✓
  - `mmcli --call 0 --start` → MM 调 QMI VOICE Dial Call（0x0020，仅 Calling Number TLV 0x01；libqmi 里 Dial Call 的 input 也只有这一个 TLV）
  - → **QMI protocol error (48): 'InvalidArgument'** → call terminated
- `qmicli --voice-get-config`：Current Voice Domain Preference: **ps-preferred**（VoLTE/IMS 优先）
- 分析：
  - 中国电信 CHN-CT (46011) 已无 2G/3G CS 网络（CDMA 退网，VoLTE-only 网络）
  - voice domain 是 ps-preferred，且 IMS 未注册（主线没有 IMS/VoLTE 管理），CS 域又没有可回落网络 → modem 拒绝 dial：InvalidArgument
  - modem 固件里有 IMS 服务：`77 IMS QMI Priv service`、`33 IMS application service`(port 92)、`18 IMS settings service`(port 94)；
  - ModemManager 1.23.4 不管理 IMS/VoLTE；libqmi 也没有 IMSA/IMSS 接口（无工具可调）
  - MM 源码分析（下载 Debian sources 1.24.2 mm-call-qmi.c / qmi-service-voice.json 确认）：
    - call_start 只设置 calling number
    - "Voice Config" 消息 input 有 Voice Domain Preference TLV 0x18（可设），但 qmicli 未暴露 set（--help-voice 只有 get-config/noop）
- **短信 SMS**：
  - mmcli --messaging-create-sms 成功创建 SMS/0（+8619918863505 "Hello gauguin mainline"）
  - `mmcli -s 0 --send` → mmcli 报"已到超时限制"；MM 日志无报错、SMS 状态 unknown
  - messaging-status: supported storages sm/me，default me
  - 推测也与 IMS/电信 SMS 相关，未深究

**新增脚本（工作区 out/）**：usb_host_check / usb_host_on_test / voice_sms_check / voice_help / voice_create_test / voice_start_test / fetch_mm_qmi_voice_src / qmicli_voice_check / qmicli_help_voice / voice_get_config / fetch_mm_src2 / check_dl_content / fetch_mm_debian* / grep_mm_voice / fetch_mm_call_qmi / view_call_qmi_ctx / fetch_libqmi_voice / libqmi_dir_list / libqmi_src_list* / libqmi_glib_list / fetch_voice_json / view_voice_json_dial / voice_json_ctx / sms_create_test / sms_test_device+run / sms_send_test / sms_status_diag

**当前设备状态**：apps32 稳定 + modem 已 online/connected（qmapmux0.0）+ USB 切到了 host 模式（vbus enabled）

**通话下一步选项**
- A) VoLTE/IMS 逆向（大工程：QMI IMSA/IMSS + IMS APN bearer，主线生态无现成方案）
- B) 换有 2G/3G 的卡（中国移动/联通）测 CS 呼叫（MM CS dial 路径）
- C) 网络电话（VoIP/SIP/微信等）走移动数据
- 或先回原优先级：Android USB 功能 → 震动/传感器/指纹等
