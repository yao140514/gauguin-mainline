
### 续42（2026-12-20 上午）用户澄清“回主线做声音、GPS那些” → GPS/GNSS 调研 + ModemManager LOC 竞态定位与修复构建 + 音频续查

**方向切换**：用户先前的“回主线把剩下的驱动先全做了”是指**主线 Linux 的声音、GPS 等硬件驱动**（不是 UEFI 驱动）。设备当前即主线 7.3.7 #144 在线（192.168.0.56，SSH OK），无需刷机；UEFI r3 仍待机（等用户回 fastboot）。

**环境/网络**
- 用户规则持续：读写前备份、中文、网络有问题告知、每轮追加本日志。
- **网络异常告知**：Windows 侧 127.0.0.1:7897 代理当前未监听（Test-NetConnection False）；WSL 直连 ports.ubuntu.com / 清华源 OK（200），gitlab/github 直连不通（超时）。设备本身**无外网**（apt 下载 Ign）；需要包时在 WSL 直连 ports.ubuntu.com 下载 deb 再 scp+dpkg。
- WSL `/tmp` 会被清理（WSL 重启），持久工作目录改用 `/home/yao14/gauguin/tmp`（mm-src、mm124、qmi-src、libqmi_1.35.2.orig.tar.gz、modemmanager_1.23.4.orig.tar.gz、modemmanager_1.24.2.orig.tar.xz）。

**GPS/GNSS 调研与进展（主线）**
- 内核：`CONFIG_GNSS` 未开、无 `/dev/gnss`、无 device-tree gnss 节点；主线 `drivers/gnss/` 仅有 mtk/serial/sirf/ubx/usb，无高通 GNSS 驱动。SM7225 的 GNSS 在 modem(MPSS) 固件内，由 **QMI LOC 服务**提供（modem.b22 中确认有 gnss/qmiLoc 字符串）。
- 设备：`qrtr-lookup` 见 node0 port96 服务类型 16 `Location service (~ PDS v2)`；ModemManager 报 modem `capabilities: 3gpp-lac-ci, gps-raw, gps-nmea, agps-msa, agps-msb`；rootfs 已有 `qmicli 1.35.2`、`qrtr-lookup`、`libqmi`、`libqrtr-glib`、`python3-gi`（`Qmi-1.0`/`Qrtr-1.0` typelib）。无 gpsd。
- `qmicli -d qrtr://0 --loc-start` 报 `QMI protocol error (46): GeneralError`；而 `--loc-get-operation-mode`(standalone)/`--loc-get-nmea-types`/`--loc-stop` 正常。
- 写 Python GI 单进程客户端（out/gps_loc_test.py：`Qrtr.Bus.new(2000)→get_node(0)→Qmi.Device.new_from_node→allocate_client(Qmi.Service.LOC, CID_NONE)→connect(position-report/gnss-sv-info/nmea/engine-state)→set_nmea_types(GGA|RMC|GSV|GSA|VTG=31)→register_events→start(session 0, min 1000)`）**全部成功**，150s 收到 1 条 position-report indication（session_status=7；室内无卫星信号，属正常）。
- 参数矩阵（out/gps_loc_case.py / gps_loc_matrix.sh）：只要先成功 `set_nmea_types`，start 的 session_id（0 或 16）、periodic/single、intermediate enable/disable、min_interval 任意组合都 START OK；不先 set_nmea（qmicli --loc-start、MM 失败路径）则 start 报 46。`--loc-set-nmea-types` 的 qmicli 参数格式未对（`gga,gsa,...` 报 unknown value），未深入（libqmi loc-start 的枚举对照见源码）。
- **ModemManager 1.23.4 失败根因**（临时给 MM 加 `--debug` + 读 MM 源码 `/home/yao14/gauguin/tmp/mm-src/src/mm-shared-qmi.c`）：
  - `setup_required_nmea_traces` 先发 `Get NMEA Types`(0x003F)，在 **response 回调里才 `g_signal_connect("get-nmea-types")`** 等指示；而本 modem 的 **indication 先于 response 到达**（日志实测 03:47:01.054876 ind → .054987 resp，差 0.1ms）→ 指示被丢 → 10s 超时 `couldn't setup required NMEA traces: Operation timed out` → 没执行 set_nmea_types → 随后 `Start`(0x0022) 被 modem 拒 `GeneralError(46)`（后续还有一条 session_status=7/session_id=0 的 Position Report 指示）。
  - 同一竞态还导致 MM 每次启动时 `Get Server`、`Get Predicted Orbits Data Source` 各 10s 超时（`couldn't load SUPL server / supported assistance data types`，仅告警）。
  - 排除项：**不是** qmi-proxy（Python 用 `Qmi.DeviceOpenFlags.PROXY` + 手动 qmi-proxy 同样 START OK）；**不是** session_id=16（sid16 正常）；**不是** proxy/flags；**不是**先前的 get_server/get_predicted_orbits 调用（out/gps_mm_full.py 完整复刻 MM 序列后 start 仍 OK）；**不是** NMEA 值（modem 已持久保存 0x1F）。
  - MM 1.24.2 源码里该逻辑同样未修（仍旧在 ready 回调里 connect）。MM 的 LOC client 为 CID 1，与其他服务各自 CID 1。
- **修复路线（进行中）**：给 MM 1.23.4 打补丁（out/patch_mm_nmea_race.py，已在 WSL 源上应用、原文件备份 `.bak-nmea-race`）：请求前先 connect `get-nmea-types`/`set-nmea-types` 信号；用状态位等 response 与 indication 都到齐再推进（timeout 仅在 response OK 后挂），避免 task 悬空；成功后正常 set_nmea_types（mask|desired）再 start。
- 设备端编译环境（已核实）：gcc 13、meson 1.6.1（/usr/local/bin）、ninja 1.11、pkg-config；`qmi-glib 1.35.2`、`mbim-glib 1.31.2`、`qrtr-glib 1.2.2`、`glib 2.80`、`gudev 238`、`systemd 255`、`polkit-gobject-1 124` 均有；缺 `dbus-1`→ 已在 WSL 下载 `libdbus-1-dev_1.14.10-4ubuntu4.2_arm64.deb` scp 到设备 dpkg -i 装好；缺 `msgfmt` → 改用 `-Dpolkit=no` 跳过 polkit 策略生成。源码包 `/tmp/mm-patched-1.23.4.tar.gz`（2.08MB）已上传，编译脚本 out/dev_mm_build2.sh（meson 配置 `--prefix=/opt/mm-patched --libdir=lib/aarch64-linux-gnu -Dintrospection=false -Dman=false -Dtests=false -Dbash_completion=false -Dexamples=false -Dgtk_doc=false -Dpolkit=no -Dsystemd_journal=false -Dsystemd_suspend_resume=false -Dudevdir=/usr/lib/udev`，ninja -j6，日志 /tmp/mm_setup.log、/tmp/mm_ninja.log）**后台运行中**。
- 设备配置改动：`/etc/systemd/system/ModemManager.service.d/debug.conf`（ExecStart=/usr/sbin/ModemManager --debug），后续测试完可去掉 --debug 保留 drop-in 换新二进制。
- 计划：编译完成后 `ninja -C /tmp/mm-build install` → `/opt/mm-patched`；停系统 MM → 手动跑 `/opt/mm-patched/sbin/ModemManager --debug`（必要时 LD_LIBRARY_PATH=/opt/mm-patched/lib/aarch64-linux-gnu）→ `mmcli -m 0 --location-enable-gps-nmea/--location-enable-gps-raw` 验证是否成功 + `--location-status/--location-get/--location-monitor` 看 NMEA/位置；通过则改 drop-in ExecStart 指向新二进制并 systemctl daemon-reload/restart；后续可加 geoclue 或 MM Location 用户态订阅、rootfs 打包。

**音频（播放无声）续查（#144 在线）**
- out/aud_probe_144.sh：`aplay -D plughw:0,0` 3s 440Hz 48k stereo → `pcm0p` state RUNNING、hw_ptr/appl_ptr 前进、aplay rc=0、无 ALSA 错误。
- dmesg 播放窗口（844.4s~847.5s）：
  - `Q6EV op=0x1009 state=2` 每 130ms（= `ASM_CLIENT_EVENT_DATA_WRITE_DONE`，period 6240/48000=130ms）→ **ASM 正常消费用户态数据**；结束时 `Q6EV op=0x1004`（CLOSE_DONE）。
  - `Q6RT open port=113 path=1 rate=48000 ch=2 bits=16` → `Q6RT matrix ret=249`（**ret 是 wait_event_timeout 剩余 jiffies，非错误**；开机 11.65s 也有一次 `ret=250`）→ **ADM 矩阵映射成功**，无 “DSP returned error”。
  - `q6afe: Q6DMA hw id=113 rate=48000 bw=16 ch=2 mask=0x0` → SWR 配置（slave_port 1/m_port 1/pcfg hs=255,he=255,si=3,o1=0,o2=0,wl=1/ch_mask=0x3）→ `SWRPE port=1 bank=0 en=1 ch_mask=0x3 reg=0x1124 before=0x3 after=0x3000003` → **`qcom_swrm_irq_handler: SWR bus clsh detected`**（MASTER_CLASH_DET 中断，驱动随即屏蔽该中断；LOS golden 未观测）→ `Q6DMA prep id=0xb030 rate=48000 bw=16 fmt=0 ch=2 mask cfg=0x0 dma=0x3` → `Q6PREP id=113 start_rc=0`（AFE prepare 成功）。
  - CLSH 状态机/寄存器仍与 LOS golden 一致（CLSH3 日志正常）；停止时 SWRPE en=0、CLSH 关断、`clk already disabled`。
- 开机 11.7~12.8s 共 20 次 `qcom-q6afe DSP returned error[1]`：`AFE enable for port 0xb030 failed -22`（用户态以 **ch=8** 打开 RX_CODEC_DMA_RX_0：`Q6DMA hw id=113 ... ch=8` → `Q6DMA prep id=0xb030 ... ch=8 ... dma=0xff` → `cmd = 0x100e5 returned error = 0x1`），**非播放路径**（播放 ch=2 成功）；确认是 phosh/pipewire 探测行为。
- 结论：ASM 数据消费、ADM 矩阵、codec 寄存器/DAPM 均已排除；剩余嫌疑在 **AFE CDC-DMA(0xb030)→SWR 传输段**（bus clash / SWR master 端口配置/HCTRL 读回 0 / 双 bank）或 codec 侧 HPH 之后。可用资源：`/sys/kernel/debug/regmap/`（各 regmap 可读写）、`/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers`、`/sys/kernel/debug/asoc/.../dapm`；无 `/dev/mem`。
- 另：dmesg 里 `watchdog: watchdog0: watchdog did not stop!` 每秒刷屏（已 900+ 次，开机 5.8s 起），`/dev/watchdog`、`/dev/watchdog0` 存在但 `/sys/class/watchdog/watchdog0/{identity,state}` 不存在；疑有进程每秒开关 watchdog，与音频无关但值得后续排查（可减少 dmesg 噪声）。

**本轮新脚本/产物（out/）**：gps_probe1..11.sh（及对应 _out.txt）、gps_loc_test.py/gps_loc_run.sh、gps_loc_case.py/gps_loc_matrix.sh、gps_nmea_sig.py(+run)、gps_mm_mimic.py(+run)、gps_proxy_test.py(+run)、gps_mm_full.py(+run)、patch_mm_nmea_race.py、dev_net_check.sh/dev_netcheck2.py/dev_nmea_vals.py/libqmi_nmea_vals.sh、dev_build_env.sh/dev_tools*.sh/dev_meson_check.sh/dev_apt_dbus.sh/dev_mm_build.sh/dev_mm_build2.sh、vendor_gps_inspect.sh/vendor_gps_dump.sh（提取 vendor_gps.conf、vendor_gnss_antenna_info.conf、vendor_izat.conf、vendor_android.hardware.gnss@2.1-service-qti.rc）、aud_probe_144.sh/aud_dmesg_grep.sh/aud_dmesg_win.sh/aud_probe_swr.sh、fetch_mm_src.sh/check_mm124.sh/mm_*.sh 等分析脚本。
