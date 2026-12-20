
### 续43（2026-12-20 上午，续42 之后）GPS 落地完成：补丁版 ModemManager（不占 LOC）+ qmi-loc-gan 守护进程；音频寄存器级续查

**GPS 最终落地（已验证可用：MM 管数据/管理，独立守护独占 QMI LOC）**
- 修复/实验过程补充：
  - 补丁 1（mm-shared-qmi.c NMEA 竞态修复）编好装到 /opt/mm-patched 后实测：Get NMEA Types 的 indication 已被正确消费（不再 10s 超时），但 MM 发 Start 仍被 modem 拒 `GeneralError(46)`。
  - 排除项补齐：非时序（Python 响应后 0ms/1.5s 发 start 均 OK）、非数据承载/3gpp-lac-ci（mmcli --simple-disconnect、--location-disable-3gpp 后仍 46）、非 proxy（PROXY 标志 + 手动 qmi-proxy 也 OK）。46 的 MM 特有根因未明（不再深挖）。
- **采用方案（已生效）**：给 MM 打补丁 2（out/patch_mm_no_loc.py：mm-broadband-modem-qmi.c `qmi_services[]` 去掉 `QMI_SERVICE_LOC`）→ MM 不再分配 LOC 客户端（`mm_port_qmi_peek_client` 为纯查询非分配，已确认）；location capabilities 只剩 `3gpp-lac-ci`；supl/assisted-data 载入遇 NULL 优雅降级。GPS 改由独立 Python 守护 `qmi-loc-gan.py` 独占 LOC。
- **设备端安装/配置（rootfs，已持久化）**：
  - `/opt/mm-patched/sbin/ModemManager`（补丁版 1.23.4；依赖库在 /opt/mm-patched/lib/aarch64-linux-gnu）；systemd drop-in `/etc/systemd/system/ModemManager.service.d/override.conf`（Environment=LD_LIBRARY_PATH=...；ExecStart=/opt/mm-patched/sbin/ModemManager，非 debug）；旧 debug.conf 已删。
  - `/usr/local/bin/qmi-loc-gan.py`（9229B，Python GI：Qrtr node0 → Qmi.Device → allocate LOC client → set_nmea_types(31) → register_events(POSITION_REPORT|GNSS_SV_INFO|NMEA|ENGINE_STATE) → start(session 0, min 1000, intermediate DISABLE, recurrence PERIODIC(1))；收 position-report/nmea/sv/engine 指示；写 `/run/qmi-loc/fix.json` 与 `/run/qmi-loc/nmea.txt`；每 30s get_nmea_types 健康检查；断线/失效自动 teardown+4s 重连）。
  - `/etc/systemd/system/qmi-loc-gan.service`（RuntimeDirectory=qmi-loc；Restart=always；已 enable，开机自启）。
  - CLI：`/usr/local/bin/gpsfix`（打印 /run/qmi-loc/fix.json 与最近 NMEA）。
  - 设备上持久备份 `/root/gps-work/`（33MB：mm-src 打补丁源码、mm-patched-1.23.4.tar.gz、ModemManager-patched/installed、qmi-loc-gan.py 等）。
- **验证结果**：
  - 安装守护后手动 20s 测试（MM 运行、5G 数据在线）：`LOC client created: ClientLoc → set_nmea_types OK → register_events OK → GNSS engine STARTED (session 0)`，收到 position-report（session_status=7, lat/lon=None, valid=false —— 室内无卫星，属正常）。
  - 启用 qmi-loc-gan 服务 + MM 换成非 debug 正式配置并重启：两者均 active；MM modem `state: connected, access tech: lte, packet service attached`；30s 健康检查通过无 FAIL（MM 重启不影响守护的 LOC 会话）。
  - 待用户验证的最后一环：**室外**跑 `gpsfix` 看 `valid=true` 与经纬度（fix.json 的 latitude/longitude/altitude/accuracy/utc/sats_used 字段；NMEA 在 /run/qmi-loc/nmea.txt）。
- MM 源码编译备忘（设备端）：gcc13/meson1.6.1/ninja；缺包处理：libdbus-1-dev 1.14.10-4ubuntu4.2（WSL 从 ports.ubuntu.com 下载 deb→scp→dpkg -i）、xsltproc 1.1.39-0exp1ubuntu0.24.04.3（同法）、-Dpolkit=no（缺 msgfmt）。meson 选项：`--prefix=/opt/mm-patched --sysconfdir=/etc --localedir=/usr/share/locale --libdir=lib/aarch64-linux-gnu -Dintrospection=false -Dman=false -Dtests=false -Dbash_completion=false -Dexamples=false -Dgtk_doc=false -Dpolkit=no -Dsystemd_journal=false -Dsystemd_suspend_resume=false -Dudevdir=/usr/lib/udev`。

**音频（播放无声）本轮寄存器级检查（#144，在线只读为主）**
- out/aud_swr_dump.sh：用 `/sys/kernel/debug/soundwire/master-2-0/qualcomm-sdw/qualcomm-registers`（1489 行 0x000-0x1740）与 slave `.../sdw:2:0:0217:010a:00:4/registers` 做空闲 vs 播放中（aplay 3s 440Hz）对比：
  - master 播放中变化仅 4 处：`0x014: 0x18c01→0x18f01`、`0x200: 0x80000000→0x80080008`（INTERRUPT_STATUS，bit3=MASTER_CLASH_DET 置位）、`0x210: 0x1ffff→0x1fff7`（INT CPU EN，bit3 被驱动屏蔽）、`0x1124: 0x03→0x3000003`（port1 bank0 PORT_CTRL：EN_CHAN=3,si=3）。
  - **0x1134 / 0x1174（port1 HCTRL bank0/1）始终为 0**（写 0xF0 不落，与之前结论一致；port2 HCTRL 也未见非零）。
  - 其它静态重要值：`0x101c=0x0f`（MCP_FRAME_CTRL bank0：row_idx=1/col_idx=7/ssp=0；根因为驱动 `qcom_swrm_ssp_period()` 直接返回 1）、`0x1048=0x3fff00`、`0x105c=0x0f`、`0x1090=0x04`、`0x1128/0x112c=0x01`、`0x1164=0x03`（port1 bank1 PORT_CTRL 无 EN_CHAN）、`0x1168=0x01`。
  - slave：**只有 DP1 bank0 CHANNELEN(0x120) 0→3**（bank1 0x130 始终 0）；DP1 0x122=3/0x128=1 静态、DP0 全 0；SCP 段 0x60/0x61/0x62（FRAMECTRL_B0 等）读回 0（debugfs 注释说 slave SCP bank 寄存器只读不可取，master 跟踪帧大小）。
  - vendor 对比：`swrm_registers.h` 的 DP 偏移（0x1124/0x1134…）与主线 v1_3 layout 完全一致；DTS `qcom,soundwire-v1.5.1` → v1_5_data(rows 50/cols 16/ssp 写 0)；vendor 对 MASTER_CLASH_DET 同样是“打印+屏蔽中断”（swr-mstr-ctrl.c 1918/2112），即 clash 在 vendor 侧处理相同，未必是根因。
- 其它：out/aud_probe_144.sh 确认播放时 PCM RUNNING/hw_ptr 前进/aplay rc=0；ASM `DATA_WRITE_DONE(0x1009)` 每 130ms；ADM `Q6RT matrix ret=249/250` 实为 wait_event_timeout 剩余 jiffies=成功；AFE `Q6PREP id=113 start_rc=0`（port 0xb030，hw id 113）在 prepare 已 start；开机 11.7~12.8s 的 20 次 `q6afe DSP returned error[1]`=`cmd 0x100e5` AFE enable 0xb030 ch=8 失败(-22)，来自用户态 8ch 探测，非播放路径。
- 音频仍无声的根因仍未定位；本轮无新的可在线验证突破，后续若继续需新思路（或在用户回来能刷内核时做数据面/寄存器对照实验）。

**本轮新脚本（out/）**：patch_mm_no_loc.py、mm_patched_*.sh、mm_state_check.sh、mm_load_supl_else.sh、mm_peek_impl.sh、mm_lookup_client.sh、mm_loc_sites.sh、mm_find_client_list.sh、mm_svc_table.sh、mm_qcomsoc_info.sh、gps_instant_test.py(+run)、gps_instant_out.txt、gps_test_disconnect.sh、gps_test_disable3gpp.sh、gps_introspect_ind.py、qmi-loc-gan.py、gpsfix、qmi-loc-gan.service、dev_gps_install.sh、dev_gps_enable.sh、gps_postcheck.sh、do_scp_gps.sh、dev_persist_work.sh、aud_swr_regs.sh、aud_swr_dump.sh、aud_swr_show.sh、aud_slave_dump.sh、aud_dmesg_grep.sh、aud_dmesg_win.sh 等及对应 *_out.txt。
