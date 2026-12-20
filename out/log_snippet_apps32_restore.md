
### 2026-12-18 续6：二分变体 apps36（macros_only）→ 用户反馈显示/触控/电源键异常 → 刷回 apps32

**变体构建**
- make_audio_variant.py 从完整 v4 DTS（备份 /home/yao14/gauguin/tmp/gauguin-full-v4.dts）生成变体：
  macros_only = 只留 va/rx/tx 宏 + pinctrl，去掉 swr1/swr2/wcd937x 及 WCD 链路
- boot-apps36-macros.img（sha 78dcba2e…3454）经 scp 上传到设备 /root 并 dd 刷入，重启后运行
- 结果：不再 ~43s 黑屏重启（说明硬复位与 swr/wcd 有关），但设备负载冲到 20→31

**用户反馈（最新）**
> "虽然不重启了，但显示有问题、触控没了、电源键也没法息屏"
- 判定是 apps36（macros_only）副作用：高负载导致显示/触控/电源键异常
- 之后 ssh 报 "Connection timed out during banner exchange"，ping 仍通

**恢复过程**
- 串口（COM25，ttyGS0）当时有 root shell，曾发送：
  sh /root/flash_boot_dd.sh /root/boot-apps32-sound2.img && sync && reboot
  有回显但随后设备无响应
- 早前启动的后台命令（重启设备并在启动早期窗口刷回 apps32）最终成功：
  写入完成、回读校验 sha256 = bb266cab…f722（= apps32）、FLASH_ISSUED
- 设备中途 ping 不通一阵（重启+WiFi 重连），之后回来
- 期间停掉卡住的后台命令 bqkoupzhrw（scp boot-apps37-swr.img 相关的残留）

### 2026-12-18 续7：设备已恢复 apps32 稳定版 + 撤销 pipewire mask

**验证结果（串口 root shell + WSL ssh）**
- uptime 0-1 min，load average 0.38（正常），声卡 card0 [X5G] 正常注册
- 串口 COM25 可读到 `root@gauguin:~#` shell（ttyGS0，自动登录 root）
- 发现：Windows PowerShell 的 ssh 无可用私钥（C:\Users\yao14\.ssh 只有 known_hosts）→
  Permission denied；**ssh 要用 WSL 的 ssh**（wsl bash 脚本方式）——本轮新增 out/wsl_ssh_check.sh
- 已撤销测试残留：rm -f /etc/systemd/user/{pipewire.service,pipewire.socket,pipewire-pulse.service,
  pipewire-pulse.socket,wireplumber.service}（之前指向 /dev/null 的 mask symlink）
  复查只剩正常的 pipewire.service.wants 目录

**当前设备状态**
- boot = apps32（sha bb266cab…f722），稳定、低负载；桌面/音频用户态恢复正常
- 本地 WSL 有 boot-apps37-swr.img（variant B = macros + swr，sha 1dda131c…e166，未上传设备）
- 高负载原因（macros_only 变体）尚未调查；~43s 硬复位根因尚未定位

**下一步**
- 把 boot-apps37-swr.img 上传到设备（设备空闲稳定时 scp，用 WSL ssh）→ 刷机测试
  （判断硬复位是 swr 还是 wcd937x 引起）
- 调查 macros_only 高负载原因（q6afecc / q6afe Unknown cmd 0x100f6 / lpass-lpi-pinctrl / 宏 runtime pm）
- 之后仍需 routing mixer（amixer/UCM）才能真正出声
- 移动网络 DeviceNotReady 悬而未决；后续优先级照旧
