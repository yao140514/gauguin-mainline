
#### 续5 补：加速度计方向镜像修复（原厂 orient=-x,-y,+z）
- 用户反馈：方向传感器镜像（方向反）
- 原厂 vendor JSON `/etc/sensors/config/sm6350_icm4x6xx_0.json` 的 `.orient`: x="-x", y="-y", z="+z"（registry `icm4x6xx_0_platform.orient` 同）
  → 挂载矩阵 diag(-1,-1,1)
- 设备新增 `/etc/udev/rules.d/99-gauguin-sensors.rules`:
  `SUBSYSTEM=="misc", KERNEL=="fastrpc-adsp*", ENV{ACCEL_MOUNT_MATRIX}="-1, 0, 0; 0, -1, 0; 0, 0, 1"`
  （iio-sensor-proxy 的 accel-mount-matrix.c setup_mount_matrix 读该 udev 属性）
- udevadm control --reload-rules + trigger change /sys/class/misc/fastrpc-adsp → udevadm info 显示 ACCEL_MOUNT_MATRIX 属性；restart iio-sensor-proxy
- monitor-sensor 仍显示 libssc "firmware matrix all 0 fallback identity" 警告（来自 SSC 固件，iio 以 udev 属性为准）
- 等待用户确认自动旋转方向是否正常
- 听筒测试：09:20:40~09:21:00 循环播放约 20s 440Hz（aplay 32768/8192，每次 0.7s 后 EIO）等待用户确认是否听到声音
