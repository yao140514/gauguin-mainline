
### 2026-12-19 续3：传感器实现完成（FastRPC + hexagonrpcd + libssc + iio-sensor-proxy 3.9）→ accel/light/compass 工作

**内核（apps39-fastrpc）**
- build-gauguin.sh 加 `--enable QCOM_FASTRPC` + 校验；同步两份脚本（WSL 备份 .bak-fastrpc-*）
- 构建（增量，很快）→ boot.img sha256 `541743eaee1f59a67358958e34ffd670b9125f6560390d7b333b98d6a892f53c`（设备 /root/boot-apps39-fastrpc.img）
- 刷机成功；`/dev/fastrpc-adsp` 出现；dmesg "no reserved DMA memory for FASTRPC"（用 iommu 动态分配，正常）
- 仅装 fastrpc 时 sensor_process 仍每 40s 崩溃（缺 sscrpcd/sensh）→ 需 hexagonrpcd

**原厂文件提取（设备 sda 上还保留原厂分区）**
- sda33 = Android `super`（有效 LP metadata，magic 0x616c4467 @4096；header @12288；逻辑分区 system/vendor/product/odm/system_ext）
  - 写 out/lp_dump.py 解析 LP 表（tables offset 相对 header 结束；extent 结构 <QIQI>；ptab=hp+header_size+p_off）
  - vendor: 物理 offset 0x23bc00 扇区, 长度 0x273518 扇区 → ssh 流式 dd 提取 1.25GB ext4 → WSL /home/yao14/gauguin/tmp/vendor-gauguin.img
  - debugfs rdump 提取 /etc/sensors（42 个 JSON config + sns_reg_config + hals.conf + judge_calibrated.json）与 /etc/acdbdata
- sda23 = `persist`（ext4 可挂载）→ /sensors/registry/registry/*（119 个 registry/校准文件）
- 部署到设备 **/usr/share/qcom/sm7225/Xiaomi/gauguin/**（hexagonrpcd 自动按 DT model/compatible 猜到此路径）：
  - sensors/config/（vendor/etc/sensors/config）
  - sensors/sns_reg.conf（vendor/etc/sensors/sns_reg_config）
  - sensors/registry/（persist sensors/registry/registry 内容；chown root:root, a+rX）
  - acdb/、socinfo/（从 /sys/devices/soc0 复制 + 手工补 hw_platform=MTP、platform_subtype/platform_version=0x00000000、platform_subtype_id=0）
  - dsp/adsp/ 空（vendor/dsp 为空）
- 设备 soc_id=459；JSON config 按 hw_platform+soc_id 匹配（459 在各列表内）

**网络 / 源码来源**
- github 走代理慢；`linux-msm/hexagonrpcd` 不存在 → 正确仓库 **linux-msm/hexagonrpc**（tags v0.5.0，main）
- iio-sensor-proxy 上游 gitlab.freedesktop.org master=3.9，含 ssc-support（drv-ssc-accel/light/compass/proximity）+ service 已带 AF_QIPCRTR
- GitHub issue #23：sns_registry 本地接口缺失常因 socinfo 文件缺（socinfo 补齐后一般解决）
- issue #29/PR #27/#31：新固件会写 registry（sns_reg_version/temp.json）需要写支持；PR #31=copy-up overlay (-O DIR)
- 我们设备（SM6350 2021 固件）日志显示 Tried to open sns_reg_version/temp.json for writing（0.4.0 拒绝但未 crash）

**设备端安装与编译（Ubuntu 24.04 arm64，gcc 13.3）**
- apt 安装：meson ninja pkg-config libglib2.0-dev libqmi-glib-dev libprotobuf-c-dev protobuf-c-compiler libgudev-1.0-dev libpolkit-gobject-1-dev libudev-dev gobject-introspection libgirepository1.0-dev python3-dev libmbim-glib-dev protobuf-compiler python3-pip
- meson 1.3.2 太旧（libssc 需>=1.4）→ WSL pip 下载 meson-1.6.1 wheel scp 到设备 `pip install --break-system-packages` → 1.6.1
- **hexagonrpc 0.4.0** → meson setup --prefix=/usr/local → 安装 /usr/local/bin/hexagonrpcd + libhexagonrpc（/usr/local/lib/aarch64-linux-gnu）
- 用户/组 fastrpc；/etc/udev/rules.d/10-fastrpc.rules（SUBSYSTEM=="misc", KERNEL=="fastrpc-*", OWNER/GROUP fastrpc, MODE 600）
- systemd 单元 /etc/systemd/system/hexagonrpcd-adsp-rootpd.service（`-f /dev/fastrpc-adsp -d adsp`）与 hexagonrpcd-adsp-sensorspd.service（额外 `-s`）；**去掉 ConditionPathExists=需 /dev/fastrpc-adsp**（首次开机时节点晚出现导致 skip）保留 `!/dev/fastrpc-sdsp`、Restart=always
- 权限修复后 sensor_process crash 停止（crash 总数定格在开机 49s 那 1 次，之后数分钟无新 crash）✓
- **libssc 0.4.4** 编译安装（/usr/local/lib/aarch64-linux-gnu/libssc.so.2、libssc.pc、头文件、/usr/local/bin/ssccli）
- **iio-sensor-proxy 3.9**：备份旧 3.5 到 /root/backup-iio-3.5 → apt remove iio-sensor-proxy → meson --prefix=/usr -Dssc-support=enabled -Dtests=false（PKG_CONFIG_PATH 加 /usr/local/lib/aarch64-linux-gnu/pkgconfig）→ 安装 /usr/libexec/iio-sensor-proxy、/usr/bin/monitor-sensor、unit、dbus conf、polkit policy
- **udev 规则补全**：3.9 自带 80-iio-sensor-proxy.rules 只给 fastrpc-adsp 设 `ssc-light ssc-compass`（缺 accel/proximity）→ 备份后 sed 追加 `ssc-accel ssc-proximity` → reload-rules + trigger /sys/class/misc/fastrpc-adsp → 属性 IIO_SENSOR_PROXY_TYPE="ssc-light ssc-compass ssc-accel ssc-proximity" + SYSTEMD_WANTS=iio-sensor-proxy.service

**验证结果**
- `ssccli --sensor accelerometer`: X≈0.04 Y≈0.24 Z≈9.72 m/s² ✓；light: 781 Lux ✓；proximity: "Unable to initialize proximity sensor: UNKNOWN" ✗
- `monitor-sensor --accel --light --compass --proximity`：Has accelerometer（tilt face-up）✓；Has ambient light ~0（初始）✓；Has compass heading≈189.8° ✓；**No proximity sensor**
- iio-sensor-proxy 日志警告 "Mount matrix provided by firmware is all 0, falling back to identity matrix"（加速度方向矩阵待设，可选）
- sensorspd 日志 `Could not open /sys/class/backlight/panel0-backlight/brightness`（DSP 读背光，非致命，可后续加映射）
- qrtr node5 仍列 service 400 等

**插曲：系统一次 RCU stall**
- 约 08:30（开机 ~1097s）起 load 28、SSH KEX 卡死、ps 挂起；串口 COM25（ttyGS0 root shell 可读写）看到 `rcu_preempt detected stalls`：CPU5 NMI 无响应、rcu_preempt kthread starved、`ufshcd-qcom 1d84000.ufshc: pwr ctrl cmd 0x17 completion timeout`（UFS 控制器超时）
- 通过串口 `reboot -f` 恢复（dmesg 重定向/sync 失败，中文报错）；重启后正常。根因未明（UFS/偶发，待观察；重启后未复现）
- 串口脚本：out/read_com25.ps1、out/com25_cmd.ps1（PowerShell SerialPort COM25 115200）、out/com25_ctrlc.ps1（发 ^C）
- 教训：设备 hang 时可用串口 shell 救；写入类诊断尽量小步

**本轮脚本**：start_build_fastrpc / deploy_fastrpc / verify_fastrpc / ssc_dev_probe / lp_dump.py / extract_vendor_img / ssc_stage_vendor_files* / ssc_build_pr31 / wait_reboot_ssh / ssc_install_services / ssc_fill_socinfo / ssc_fix_units_start / ssc_build_libssc* / ssc_build_iio39 / ssc_fix_udev_rule / ssc_test_iio / read_com25.ps1 / com25_cmd.ps1 等

**下一步**
1. 重启验证：hexagonrpcd 两服务 + udev 触发 iio-sensor-proxy 是否开机自动工作（monitor-sensor）
2. proximity（adux1050）为何 UNKNOWN（ssccli 报 init fail）；accel mount matrix；backlight 映射
3. 写日志/进入下一项「声音」等
