
### 2026-12-19 续2：传感器调研 → 走 ADSP SSC 路线（libssc + FastRPC）；实现待做

**设备现状与调研**
- 设备 /dev/i2c-0 只有 aw8624（0x5a）；其它 i2c 控制器未在 DTS 启用；下游 DTS 无 sensor 节点
- qrtr-lookup：node 5（ADSP）有 **`400 Snapdragon Sensor Core service`（port 12）** → 传感器由 ADSP SSC 管理（AP 无直接 i2c 访问）
- ADSP sensor_process PD 每 40s 崩溃（USER-PD DOG stalled initialization）仍在
- 内核 .config：**CONFIG_QCOM_FASTRPC=m**（rootfs 无 /lib/modules = 不可用）；设备无 /dev/fastrpc*
- 主线 sm6350.dtsi 已有 fastrpc 节点（adsp/cdsp glink-edge，compatible "qcom,fastrpc"），fastrpc.c 匹配 "qcom,fastrpc" → 只需把 CONFIG_QCOM_FASTRPC 改 =y
- 方案（postmarketOS 的 Qualcomm SSC 支持，MR 4050）：**libssc**（QMI service 400 + protobuf-c，基于 libqmi/glib）+ **iio-sensor-proxy**（需 libssc 集成版）+ 可能 **hexagonrpcd（sensh）**（FastRPC 提供给 DSP 的文件访问）+ vendor 的 sensor 配置/校准文件
- 已克隆 libssc（codeberg dylanvanassche/libssc）→ /home/yao14/gauguin/libssc（README 依赖：libqmi-dev>=1.33.4、glib-dev、protobuf-c-dev、gobject-introspection-dev；meson 构建）
- 设备 apt：iio-sensor-proxy 3.5-1build2 **已安装**（是否含 libssc 集成待查）；protobuf-c-compiler/libprotobuf-c-dev 1.4.1 可装；libqmi-glib-dev 1.35.2 可装

**下一步（传感器实现，待做）**
1. 查 libssc 的 docs/（FastRPC、hexagonrpcd 是否必需、iio-sensor-proxy 版本要求）
2. 内核：build 脚本 --enable QCOM_FASTRPC（=y）→ 重新构建（v2 DTS + 音量键 + FASTRPC）→ 刷机 → 验证 /dev/fastrpc-* 出现 & ADSP sensor PD 崩溃是否消失
3. 设备上安装依赖并编译安装 libssc（libqmi-glib-dev / libprotobuf-c-dev / protobuf-c-compiler / libglib2.0-dev / gobject-introspection / meson/ninja）
4. 获取支持 libssc 的 iio-sensor-proxy（看上游 >=3.6 或 pmOS 补丁），替换 Ubuntu 3.5
5. 核实 vendor sensor 配置/校准文件（ADSP sensor PD 需要，来自原厂 vendor 分区）
6. 验证：monitor-sensor --accelerometer / --light / --compass 等（Phosh 自动旋转/亮度）
