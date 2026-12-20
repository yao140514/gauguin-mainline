# 摄像头调研对话记录（子任务，2026-12-19）

## 用户任务
在 Redmi Note 9 Pro 5G (gauguin / SM7225) 上只读调研：摄像头硬件型号、主线驱动现状、坏 sensor 自动切换 + 小摄像头单独拍照可行性，输出中文结构化报告。补充：后置 4 摄 = 108MP 主摄 + 8MP + 2MP + 2MP（dual LED flash），前置 16MP（无闪光）。

## 执行过程（只读，无内核源码修改、无刷机/重启）

### 1. 设备探测（失败）
- 指令：`wsl bash -lc "scp out/probe_cam1.sh root@192.168.0.56:/tmp/ && ssh root@192.168.0.56 'sh /tmp/probe_cam1.sh'"`
- 结果：`ssh: connect to host 192.168.0.56 port 22: No route to host`
- 复测：WSL `ping 192.168.0.56` → `Destination Host Unreachable`；`ip neigh` 显示 `192.168.0.56 ... FAILED/INCOMPLETE`；WSL 网段 192.168.0.0/24 扫描在线主机无 .56。
- 结论：设备当前不在线（网络/设备侧问题），无法采集 dmesg、/proc/device-tree、/sys/bus/i2c、/dev/video* 等运行时证据。以下均为静态分析。

### 2. 设备树 / vendor 资料
- linux-7.3.7 `sm7225-xiaomi-gauguin.dts`（960 行）无任何 cam/cci 节点引用。
- `sm6350.dtsi`：cci0@ac4a000 (2176)、cci1@ac4b000 (2223)、camcc@ad00000 (2265)，均无 camss 节点；cci 默认 disabled。
- `fork-7.2/arch/arm64/boot/dts/qcom/sm6350.dtsi` 含完整 `camss: isp@acb3000` 节点（2252 行起，status=disabled），7.3.7 树中缺失该节点。
- `los24/arch/arm64/boot/dts/vendor/qcom/camera/gauguin-camera-sensor-mtp.dtsi`（已复制到 out/）：5 个 sensor 的 CSI/CCI/MCLK/RESET/供电定义。
- `tmp/vendor-gauguin.img`（ext2，只读 debugfs 查看）`/lib64/camera/` 确认 sensor 模组：
  - gauguin_s5khm2（sunny/ofilm, wide 108MP）/ gauguin_imx682（sunny, wide 64MP 变体 Mi 10T Lite）
  - gauguin_ov8856（ultra 8MP）、gauguin_hi259（macro 2MP）、gauguin_ov02b1b（depth 2MP）、gauguin_ov16a1q（front 16MP）
- PM8008：vendor 在 `qupv3_se10_i2c@0x8`（mainline i2c10），reset tlmm58 / irq tlmm59；主线 gauguin DTS 尚未实例化 pm8008（i2c10 仅 aw8624@0x5a）。

### 3. 主线支持
- camss.c：`sm6350_resources` (5650 行)、compatible `qcom,sm6350-camss` (5761)，4 CSIPHY、4 CSID、3 VFE + 1 lite；绑定 `qcom,sm6350-camss.yaml`。
- camcc：`CONFIG_SM_CAMCC_6350=y`（.config:5804），cvamcc-sm6350.c 存在。
- 配置：`CONFIG_VIDEO_DEV=m`、`VIDEO_QCOM_CAMSS=m`、`V4L2_FWNODE=m`、`V4L2_ASYNC=m`、`VIDEOBUF2_DMA_SG=m`，build-gauguin.sh 注释 rootfs 无 /lib/modules，=m 不可用。
- sensor 驱动：仅 `ov8856.c` 存在（=.config:3826 `# CONFIG_VIDEO_OV8856 is not set`）；hi259/ov02b1b/ov16a1q/s5khm2/imx682 均无主线驱动；邻近有 hi556/hi846/hi847、ov02a10/c10/e10。
- async notifier：camss.c `camss_subdev_notifier_complete` (5188) 才建立 sensor→csiphy 链接并注册 subdev 节点；任一端口 sensor 绑定失败会阻塞 complete。

### 4. 自动切换可行性
- 坏的 sensor 若在 DT 图形里但 probe 失败 → notifier 卡住 → 所有 sensor 都无法接入 media graph。
- 方案：DT 只写可用 sensor（启动前探测选择 DTB）或小改 camss 支持逐 sensor 绑定；用户态枚举 media 节点依次尝试，失败回退。
- 小摄像头：macro=Hi259 (csiphy0/cci0 master0/MCLK1 gpio30/reset gpio35)，depth=OV02B1B (csiphy0/cci0 master1/MCLK4 gpio33/reset gpio38)，两者共享 csiphy0 不能同时出流；均需新写主线驱动。
- 近期可落地：OV8856 8MP 超广角（csiphy3, cci1 master0, MCLK2 gpio31, reset gpio36）已有主线驱动。

## 输出
- 产出脚本/复制文件：`out/probe_cam1.sh`、`out/sweep_lan.sh`、`out/inspect_vendor_img.sh`、`out/inspect_vendor2.sh`、`out/dump_cam_so.sh`、`out/check_bins.sh`、`out/gauguin-camera-sensor-mtp.dtsi`。
- 最终中文报告已在回复中提交。
