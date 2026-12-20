
### 2026-12-19 开机恢复；GPU 实测（freedreno/glmark2 正常）；音量键适配开工

**用户**："已开机"（此前设备离线；另上轮问：USB 设置里控制？GPU 为何像 CPU 渲染？已先文字答复）

**开机状态**
- uptime 0 min、load 0.70；USB role=device（重启默认）、otg-vbus disabled；声卡 X5G 在；WiFi 192.168.0.56 恢复；modem 自动上线正常
- 桌面 = Phosh（phoc + gnome-session --session=phosh + phosh + phosh-osk-stub + gnome-terminal），无 Xwayland

**GPU 渲染诊断（实测）**
- phoc journal：`GL vendor: freedreno`、`Using EGL_PLATFORM_DEVICE_EXT`、GLES2 扩展列表
- DRM：card1 = msm_dpu（ae01000.display-controller），renderD128；a630_sqe.fw / a619_gmu.bin 载入
- GPU devfreq 3d00000.gpu：253/355/430/565/650/800MHz，simple_ondemand；trans_stat 见升到 800MHz（正常）
- dmesg 警告 adreno supply vdd/vddcx not found（dummy regulator，不影响）
- CPU cpufreq：policy0（A55 schedutil）/policy6（A77 schedutil）正常
- **glmark2-es2-wayland --off-screen**：GL_VENDOR freedreno、GL_RENDERER FD619、OpenGL ES 3.2 Mesa 25.2.8；1080x2259 大多 300-400 FPS，Score 315（已 apt 安装 glmark2-es2-wayland）
- 结论：GPU 驱动与合成器正常用 GPU。"像 CPU 渲染"来自特定组件：Phosh 是 GTK3（Cairo 软渲染 UI）、Firefox 软件 WebRender、无硬件视频解码（视频 CPU 软解）

**音量键适配（进行中）**
- 现状 `/proc/bus/input/devices`：仅 pm8941_pwrkey（电源键）、触摸、haptics、USB offload jack → 无音量键
- 下游 gauguin-sm6350.dtsi：
  - vol_up: gpios=<&pm6350_gpios 2 GPIO_ACTIVE_LOW>, linux,code=KEY_VOLUMEUP, pinctrl key_vol_up_default(gpio2/normal/input-enable/bias-pull-up/power-source<0>), wakeup, debounce 15
  - 音量下 = pm6350 PON resin（PON_POWER_ON_TYPE_RESIN）
- 主线：gauguin.dts 已 include pm6350.dtsi（pwrkey 已在工作）；pm6350_resin 默认 status=disabled；pm8941-pwrkey 驱动无 linux,code 时默认 KEY_POWER（所以 resin 必须显式 KEY_VOLUMEDOWN）；gpio pinctrl 参考 sm6350-sony-xperia-lena-pdx213.dts
- **新增 patches/patch_volume_keys.py**（幂等标记 "gauguin volume keys v1"）：
  include pmic-gpio.h/input.h；&pm6350_gpios key_vol_up_default；&pm6350_resin{linux,code=KEY_VOLUMEDOWN; status=okay}；根级 gpio-keys vol-up（gpio2 active low）
- build-gauguin.sh（工作区+WSL 两份，备份 .bak-volkeys）：
  - 2.13b 音量键 调用 patch_volume_keys.py
  - **注释掉 patch_sound_codec_dts.py / patch_sound_codec_fix.py**（第一次构建发现它们会把 v3/v4 codec 加回 DTS → 会变成 43s 硬复位版本；已 StopCommand 停止第一次构建）
- **DTS 恢复 apps32 等效**：先前内核树 DTS 是 variant B（apps37 二分），用 out/restore_dts_v2.py 从 /home/yao14/gauguin/tmp/gauguin-full-v4.dts 截掉 "gauguin sound codec v3" 起内容 → 701 行 v2 DTS（无 vamacro/wcd9370）；variant B 存 /home/yao14/gauguin/tmp/gauguin-variant-b.dts
- 重新构建中（后台，日志见 command-execution/b38063851e42fa0e4384dd891900be5d/output.log）：确认 "volume keys patch applied"、声音段仅 sound card v2（无 codec）
- 下一步：构建完成 → 上传 boot.img（命名 boot-apps38-volume）→ dd 刷机 → 重启验证：/proc/bus/input/devices 出现 gpio-keys(Volume Up)/pm8941_resin(Volume Down)，按音量键实测

**本轮新增脚本（工作区 out/）**：gpu_usb_status_check / gpu_freq_check / gpu_more_check / gpu_bench_prep / gpu_bench_install / gpu_glmark_run / volume_keys_check / find_gauguin_key_dts.py / find_vendor_dts.py / grep_vendor_keys.py / view_vendor_key_defs.py / volkeys_mainline_check / find_pm6350_mainline / gauguin_pmic_check / pwrkey_driver_check / sony_pinctrl_view / dts_state_check / restore_dts_v2.py / sync_volkeys_build / sync_and_restore_dts
