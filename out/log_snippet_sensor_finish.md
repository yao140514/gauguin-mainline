
### 2026-12-19 续4：传感器收尾 — 重启验证通过 + hexagonrpcd 升级 PR31(overlay) + proximity 未识别（已知问题）

**重启验证（08:48 重启，38s SSH 回来）**
- udev：/dev/fastrpc-adsp → IIO_SENSOR_PROXY_TYPE="ssc-light ssc-compass ssc-accel ssc-proximity"、SYSTEMD_WANTS=iio-sensor-proxy.service
- 服务全 active：hexagonrpcd-adsp-rootpd / hexagonrpcd-adsp-sensorspd / iio-sensor-proxy；sensor_process crash 总数 **0**
- sensorspd 首次启动时 /dev/fastrpc-adsp 尚不存在 → fail 后 3s 自动重试成功（Restart=always 生效）
- monitor-sensor：Has accelerometer（tilt face-up）、ambient light 781.4 lux、compass heading≈190°；**No proximity sensor**
- 日志告警 "Mount matrix ... all 0, falling back to identity"（加速度方向待设 ACCEL_MOUNT_MATRIX，可选）

**hexagonrpc 升级 PR #31（0.5.0+，copy-up overlay 写支持）**
- 源码：xiaquwan1001/hexagonrpc head a23886a1（基于 main da7a3742）→ /root/ssc-build/hexagonrpc-pr31；meson --prefix=/usr/local → /usr/local/bin/hexagonrpcd（152896B，含 `-O DIR`）
- 备份原 0.4.0：/usr/local/bin/hexagonrpcd.bak-0.4.0
- /var/lib/hexagonrpcd/overlay（fastrpc:fastrpc）；sensorspd unit 备份后 ExecStart 加 `-O /var/lib/hexagonrpcd/overlay`
- 效果：sensorspd 日志干净（不再刷 "Tried to open sns_reg_version/temp.json for writing"）；overlay 目录为空（本机 DSP 本次未再写）；accel/light/compass 照常，crash 0
- 备注：PR31 meson install 附带装的 /usr/local/lib/aarch64-linux-gnu/systemd/system/*.service 不生效（/etc/systemd/system 同名优先）

**已知问题 / 待办**
- proximity（adux1050 pollux/castor）ssccli 报 "Unable to initialize proximity sensor: UNKNOWN"（iio-sensor-proxy 也 No proximity sensor）→ 未解决；不影响 accel/light/compass
- 加速度 mount matrix（固件回 0）→ 可选后续
- sensorspd 日志 `Could not open /sys/class/backlight/panel0-backlight/brightness`（PR31 后未复现/非致命，可选映射）
- 此前 RCU stall + UFS 超时（CPU5 卡死）重启后未复现，继续观察
- **下一项：声音**（按规划顺序 传感器→声音→通话→指纹→NFC→摄像头→剩余硬件→优化→github→UEFI→Android）
