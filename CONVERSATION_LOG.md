# 对话全过程记录

## 2026-12-04 会话一：小米 Note 9 Pro 5G (gauguin / SM7225) 主线 Linux 移植

### 用户需求
- 设备：小米 Note 9 Pro 5G（骁龙 750G，代号 gauguin，SM7225，国行 M2007J17C）
- LOS 页面：https://wiki.lineageos.org/devices/gauguin/variant3/
- 上传文件：
  - `android_kernel_xiaomi_gauguin-lineage-24.0 (1).zip`（下游 4.19 ACK 内核源码，240.8MB）
  - `小米Note9Pro_750G_主线内核移植资料.md`（移植参考资料）
- 后续要求（用户）：主线不一定要 7.2，更新的更好；要方便随版本更新；已开启 7897 代理；要下载的文件给出链接

### 环境事实
- WSL2 Ubuntu 22.04.5，18 核 / 23GB 内存 / 892GB 可用，sudo 免密
- 工具链：aarch64-linux-gnu-gcc 11.4.0、clang 14、bison/flex/bc/pahole 已装
- WSL 内 /home/yao14/gauguin 已有旧资产：ACK 4.19 源码(src/k419-src)、5.10 内核(kernel)、clang toolchain、repack_susfs（此前 Android 内核工作，与本次无关）
- 网络：GitHub 直连约 22KB/s（慢）；清华/阿里镜像可用但波动（8MB/s ↔ 20KB/s）；Windows 侧 Clash 7897 可用（Windows 侧 curl 走代理 200），WSL 无法访问 127.0.0.1:7897；GitHub codeload 经代理返回 429
- 决策：改用官方 Linux 7.3.7（清华/阿里镜像）+ 独立补丁集（CSOT 面板驱动 + gauguin DTS），便于跟随版本升级

### 关键发现（来自参考资料与笔记仓库）
- 设备 = SM7225 (Bitra)，GPU Adreno 619，屏 CSOT NT36672C (j17-42-02-0b) + DSC
- 4 个坑：fastboot erase dtbo、kernel-cmdline.d 补齐、删 /boot 挂载、内核包版本压过上游
- 官方 7.3.7 无 panel-tianma-nt36672c 驱动（需自带 CSOT 驱动）；有 pm6350/pm6150l rpmh regulator 支持
- pmOS deviceinfo 的 bootimg 参数：header_version=2, pagesize=4096, offset_dtb=0x01f00000, kernel=0x8000, ramdisk=0x01000000, tags=0x100
- 推荐 cmdline: arm-smmu.disable_bypass=0 ignore_loglevel clk_ignore_unused pd_ignore_unused regulator_ignore_unused console=tty0 panic=0 PMOS_NO_OUTPUT_REDIRECT pmos.nosplash

### 执行过程

#### [命令 1] 读取参考文档 + 列出附件目录
- Read 参考文档；Shell 列出 attachments
- 结果：成功，得出设备路线结论

#### [命令 2-5] 环境探测
- Windows 解压 ACK 失败（tar Invalid argument，7 万文件），改在 WSL 解压成功（1.3GB）
- WSL 环境确认：Ubuntu 22.04、aarch64-gcc、网络测试

#### [命令 6-10] 参考仓库与源码获取
- clone gauguin-mainline-notes 成功（700KB，含 panel-csot-nt36672c.c、build.sh、VM-RUNBOOK.md）
- clone linux-sm6350 过慢（22KB/s）放弃
- 下载官方 linux-7.2.tar.xz（清华 8MB/s）成功并解压
- 下载 fork 的 sm7225-xiaomi-gauguin.dts（9488B，完整）、deviceinfo、APKBUILD、config（不完整 206/222KB）
- 按用户要求改用 Linux 7.3.7

#### [命令 11-14] 用户上传 linux-7.3.7.tar.xz（155.2MB）
- 复制到 WSL 并 xz -t 校验通过，解压成功
- 检查：sm7225.dtsi / sm7225-fairphone-fp4.dts / pm6350.dtsi / pm6150l.dtsi 均在；无 tianma nt36672c 驱动；pm6350_vreg_data 存在

#### [命令 15-17] 安装 gauguin 补丁到 7.3.7 内核树
- 备份 Makefile.bak / Kconfig.bak / Makefile.bak
- DTS：model 改为 "Xiaomi Redmi Note 9 Pro 5G"，面板 compatible 改 "csot,nt36672c"
- 面板驱动 panel-csot-nt36672c.c（11414B）拷入 drivers/gpu/drm/panel/
- 注册：arch/arm64/boot/dts/qcom/Makefile 加 dtb-$(CONFIG_ARCH_QCOM) += sm7225-xiaomi-gauguin.dtb
- 注册：drivers/gpu/drm/panel/Makefile 加 obj-$(CONFIG_DRM_PANEL_CSOT_NT36672C)，Kconfig 加 config DRM_PANEL_CSOT_NT36672C

#### [命令 18-19] 验证
- make arm64 defconfig + qcom/sm7225-xiaomi-gauguin.dtb 编译通过
- dtb 内容确认：model、compatible、msm-id(<434 0x10000>,<459 0x10000>)、board-id<35 0>、csot,nt36672c
- 后台启动 defconfig Image 试编译（验证 gcc 11 工具链）

### 2026-12-05 继续

#### [命令 20-22] 用户上传三个文件（config / fork 源码 / pmaports）
- config-final.aarch64：222303 字节、8062 行、2256 个 CONFIG 项，完整
- fork-7.2.tar.gz（265MB）、pmaports-gauguin.tar.gz（19.6MB），解压成功
- 对比结论：pm6350.dtsi / pm6150l.dtsi / sm7225.dtsi 与官方完全一致；sm6350.dtsi 差异仅相机/音频（gauguin 不用）；gauguin DTS 只差我改的 model 和面板 compatible

#### [命令 23-25] 生成配置
- cp config-final.aarch64 .config && make olddefconfig 成功
- 关键项确认：DRM_MSM=y、DRM_DISPLAY_DSC_HELPER=y、SCSI_UFS_QCOM=y、QCOM_GDSC=y、REGULATOR_QCOM_RPMH=y、QCOM_RPMHPD=y、BLK_DEV_INITRD=y
- scripts/config --enable DRM_PANEL_CSOT_NT36672C → =y
- 发现 USB_CONFIGFS/LIBCOMPOSITE/F_RNDIS 是 =m（initramfs 无法用），需改 =y 后重编

#### [命令 26-28] 构建最小 initramfs
- 从清华 Alpine 镜像取 busybox-static 1.38.0 aarch64（1.1MB 静态）
- 构建 /home/yao14/gauguin/initramfs：init 脚本含 configfs RNDIS gadget + 172.16.42.1 + telnetd
- 编写 `/scripts/mkbootimg.py`（Android boot header v2，1660 字节头，pagesize 4096，各 offset 按 deviceinfo）

#### [命令 29-31] 完整编译启动
- make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- -j18 Image dtbs（后台）
- 07:39 编译成功：Image 34.8MB

#### [命令 32-36] USB gadget 内建 + 重编
- USB_CONFIGFS/LIBCOMPOSITE/F_RNDIS/ACM 由 =m 改 =y（initramfs 内需要）
- make olddefconfig + 增量编译成功

#### [命令 37-44] 打包与验证
- initramfs：665KB（busybox 1.38 aarch64 静态 + RNDIS gadget + telnetd）
- boot.img：35.8MB，file 识别 Android bootimg，header v2 / pagesize 4096 / kernel 0x8000 / ramdisk 0x1000000 / dtb 0x1f00000 / dtb_size 62840
- strings 确认镜像内含 "Xiaomi Redmi Note 9 Pro 5G" 与 "xiaomi,gauguin"
- 产物同步到工作目录 out/

#### [命令 45-47] 一键构建脚本
- scripts/build-gauguin.sh：下载(清华→阿里备用)+补丁+配置+编译+initramfs+boot.img
- WSL 中完整跑通（增量模式）

### 最终交付（2026-12-05）
工作目录 `C:\Users\yao14\Documents\Trae-CN\temp_20261204_01`：
- `out/boot.img`（35.8MB，可直接刷入）
- `out/Image`、`out/sm7225-xiaomi-gauguin.dtb`、`out/initramfs.cpio.gz`
- `patches/`：sm7225-xiaomi-gauguin.dts、panel-csot-nt36672c.c、config-postmarketos-qcom-sm6350.aarch64、initramfs-init、mkbootimg.py
- `scripts/`：build-gauguin.sh（一键升级构建）、mkbootimg.py

### 刷机步骤（Windows，fastboot 36 已装）
```
fastboot devices
fastboot oem device-info        # 确认 Device unlocked: true
fastboot erase dtbo             # 关键：ABL 否则用 Android dtbo
fastboot flash boot boot.img
fastboot reboot
```
首刷验证：USB 插入，Windows 出现 RNDIS 网卡 → telnet 172.16.42.1 23
恢复 Android：刷回官方 boot.img + dtbo.img

### 后续升级方法
WSL 中执行 `bash /home/yao14/gauguin/scripts/build-gauguin.sh <新版本号>`

### 第二阶段（未做）
- 完整 rootfs（pmaports/pmbootstrap：Alpine + systemd 或 console UI）
- 触摸（vendor SPI Novatek 驱动移植）
- WiFi/BT/音频/相机/基带

### 补充（2026-12-05）：主机"以太网 5"线索
用户提到"以太网 5"是之前连另一台设备用的网卡。核查：
- 注册表历史网卡存在：以太网 5 = GUID {49BBC5A6-F497-4164-BEC1-1B303D3E46EB}
- PnPInstanceId = USB\VID_1D6B&PID_0112&MI_02 → Linux Foundation CDC-ECM gadget
- 该网卡保留静态 IP 192.168.137.1/24（Windows ICS 默认段），当前设备未插入故不在活动列表
- 处理：内核开启 CONFIG_USB_F_ECM/CONFIG_USB_CONFIGFS_ECM，initramfs 同时提供 RNDIS+ECM
- 手机侧接口同时配置 172.16.42.1/24 与 192.168.137.2/24，插线后 PC 侧无需改 IP：
  telnet 192.168.137.2（对应旧"以太网 5"）或 172.16.42.1
- 已重编内核并重新打包 boot.img（35.8MB）

### 2026-12-05 真机启动与显示排查（重大进展）
**内核已成功启动**（屏幕照片 + 串口 XCOM 双重验证）：
- Linux 7.3.7 #6/#7 aarch64，UFS 全部分区识别（sda 118GB、43 分区、sdb~sdg 各 LUN）
- USB gadget：UDC a600000.usb，RNDIS+ECM+ACM 三条通道
- 串口通道（COM25，115200）验证可用：`uname -a`、`dmesg`、`free -m` 正常
- 内存 5.4GB（6GB 版本设备）

**telnet 失败根因**：Alpine busybox 未编译 telnetd/httpd（`telnetd: not found`），改用 busybox nc 管道 shell + USB 串口双通道（rev4）

**显示问题（未解决）**：
- 屏幕显示来自 bootloader simple-framebuffer（DTS framebuffer@a0000000），非 DSI
- `DSI PLL(0) lock failed, status=0x00000000`（probe 阶段）
- `dsi0_pll_bit_clk: Zero divisor`（power_on 时）；回退 7.3 新增 clk_round_rate 逻辑无效
- regulator_summary：vreg_l18a 792mV/2 用户正常，dsi-vdda 21mA；panel vddio 0mV（probe 失败未 enable）
- clk_summary：PLL 实际锁定 VCO 1.64GHz、byte 102.5MHz、pclk 136.66MHz（DSC 调整值）
- ABL cmdline 报告 `msm_drm.dsi_display0=qcom,mdss_dsi_j17_36_02_0a_dsc_video` → **天马屏（36）**，与参考文档的 CSOT（42）矛盾
- 驱动对比：dsi_host/dsi_phy_10nm/gcc-sm6350/dispcc-sm6350 均无本质差异（7.3 仅上游演进）
- **A/B 测试**：已编译 fork 7.2 原版（天马驱动 + tianma DTS + 开启 TIANMA_NT36672C/USB gadget）→ boot-fork72.img（10:04）
- 7.3.7 树中已预置 panel-tianma-nt36672c.c（新 API 兼容），Kconfig/Makefile 已注册，待测试结果决定切换

### 2026-12-05 后续（压缩记录）
- 用户决定继续 mainline 路线（放弃转 ACK：Qualcomm 无 SM7225 5.x/6.x vendor 内核，ACK 6.18 无 SM7225 驱动，LOS 官方仍是 4.19.325）
- rootfs：Alpine(2G) → 应用户要求改 Ubuntu 24.04.5 LTS(6G)。Ubuntu Base 不含 systemd（87 包），从 ports.ubuntu.com 手动补 systemd 255.4-1ubuntu8.19 五件套（libsystemd0/libsystemd-shared/systemd/systemd-sysv/udev），dpkg-deb -x 直解
- rootfs 刷入后 mount sda35 报 JBD2: no valid journal superblock（fastboot sparse 写入跳过零块与残留数据冲突）→ 修复：astboot erase userdata 后重刷
- 配置：root 密码 gauguin、ttyGS0 getty、systemd-networkd 10-usb.network（usb* 172.16.42.1+192.168.137.2）、default.target=multi-user、fstab 挂 /dev/sda35
- 诊断内核 boot-diag.img 编译完成（DSI_PHY_DIAG：打印 PHY 寄存器读值 + 0x5a5a5a5a 写测试回读），待用户刷机回传
- 用户提供《Android on mainline 7.3.6 计划》文档，完成分析：计划可用度 80%，5 处按实测修正（显示层级误判/fastboot boot 受 dtbo 限制/触摸 SPI 低估/AOSP 时间翻倍/config 迁移未展开），风险重排后 DSI PHY 为第一阻塞项

### 2026-12-12 代码排查（用户要求再查代码）
**结构级发现：ACK 4.19 的 DSI PLL 与 mainline 走完全不同代码路径**
- 下游 drivers/gpu/drm/msm/dsi/phy/dsi_phy_10nm.c 仅 223 行（无 PLL 代码）
- 真正 PLL 在 techpack/display/pll/dsi_pll_10nm.c（2181 行），驱动独立（mdss_pll_resources 框架），DTS 节点 qcom,mdss_dsi0_pll 单独定义（lagoon-sde-pll.dtsi）
- gdsc_base (0xaf03000) 仅用于 is_gdsc_disabled() 检查（读 GDSCR BIT(31)），不投票；PLL 资源使能只有 AHB iface_clk（与 mainline 等价）
- 下游 lagoon DSI PLL 开 SSC（qcom,dsi-pll-ssc-en, down-spread）

**序列对比结论（治本方向确定）**
- hzindep_reg / commit：下游与 mainline 完全一致（值逐一相同）✓
- 唯一差异：下游 vco_10nm_set_rate 开头调 dsi_pll_init_val() 写 41 个 PLL 模拟寄存器默认值（band-select 校准组 0x034-0x060、GAIN=0x42、LOCKDET=0x30、MASH=0x03、RATE_CHANGE=0x01、BIAS_CONTROL 等），mainline 完全没有此函数
- mainline generated/dsi_phy_10nm.xml.h 是裁剪版（37 寄存器），init_val 的 39 个偏移需裸写（0x008/0x00c/0x014/0x018/0x028/0x034~0x060/0x084~0x098/0x09c/0x0a0/0x0ac/0x0b0/0x0c8/0x0ec/0x108/0x16c/0x17c/0x188/0x190/0x194/0x198/0x19c）

**probe 期错误无害性分析（重要更正）**
- 0.58s lock failed：dsi_phy probe 注册 PLL 时钟时触发 vco_prepare，此时 PHY 模拟域无电，读全 0 正常，fp4 同样会有
- 0.74s Zero divisor：panel driver probe → mipi_dsi_attach → dsi_dev_attach 直接触发 dsi_mgr_bridge_pre_enable → host power_on（PHY 尚未 phy_enable），clk 链 recalc 读 0 → 除零；fp4 类似时序
- 此前 recalc 零值回退补丁无效原因：回退目标 vco_current_rate 在该时刻也为 0（set_rate 未被调用过）；应回退 min_pll_rate（非零）
- 屏幕从未真正点亮过 DSI：一直靠 bootloader simple-framebuffer，且无 DRM 用户态消费者触发完整 modeset

**本次修复**
1. 移植 lagoon dsi_pll_init_val 进 mainline dsi_phy_10nm.c（39 裸偏移 + CORE_INPUT_OVERRIDE/SSC_CONTROL 用现有宏），插入 vco_set_rate 的 setup_config 之前（与下游位置一致）
2. recalc 零值回退改为 min_pll_rate
3. 保留 DSI_PHY_DIAG 探针（一并验证）
4. 产物 boot-lagoon1.img

### 2026-12-12 收尾（构建链路固化 + 产物校验）
- build-gauguin.sh 已加入 "2.5/6 lagoon DSI PLL 补丁" 步骤（grep 幂等判断，升级内核版本后自动重放），bash -n 通过，已同步 WSL /scripts
- patches/patch_lagoon_pll.py 支持路径参数（默认相对路径），已同步 WSL /patches
- 源码级确认：init_val 定义 L217、调用 L314、CFG0 防护 L575、recalc 回退 L518
- 目标文件 dsi_phy_10nm.o (08:41:21) 晚于源码 (08:41:19)，反汇编可见 0x4f 常量写入 → init_val 被内联进 vco_set_rate，确认编入
- 产物：out/boot-lagoon1.img (35,835,904 B, 12-12 08:42)，已同步工作目录 out/
- 重要更正：12-05 那次"回退无效"结论不成立——当时从 tar 恢复干净源码时把回退补丁一起清掉了，boot-gdsc.img 实际不含该补丁；本次才是第一次真正带上三层修复验证
- 待用户刷机回传：dmesg | grep DSI_PHY_DIAG 与 dmesg | grep -iE "pll|dsi|nt36672"

### 2026-12-12 用户问：按《Plan Android on mainline 7.3.6》执行会怎样
- 对照结论：Phase 0-3 已实际完成（计划估 2-4 周的 Phase 3 我们 1 天走完）；未做的是 Phase 0 的 persist/modemst/fsg 备份
- 计划两处硬错误（gauguin 实测）：① fastboot boot 不可用（ABL 从 dtbo 选 DTB，须 erase dtbo + flash boot）② Phase 4 显示项只提"移植面板 init sequence"，真实卡点是 PLL 模拟寄存器 init_val（已定位并修复）
- 工具链差异：当前 GCC 11，Phase 5 起需切 Clang (LLVM=1) 以匹配 AOSP
- 建议顺序：补备份 → 显示(进行中) → 触摸(SPI Novatek 移植) → 内核 Android 化 + Clang 重编 → Waydroid 验证 → AOSP
- 已提醒：userdata 当前是 Ubuntu rootfs，AOSP 阶段需改为 super + userdata 布局

### 2026-12-12 DSI PHY 诊断结果分析（关键突破）
用户刷 boot-lagoon1.img 后回传 DSI_PHY_DIAG：
- 0.557s（probe 注册 PLL 时钟）：CMN_CTRL_0=0, PLL_STATUS=0, DEC=0, 写测试回读 0 → PHY 未上电，正常
- 0.729s（真正 pre_enable 期）：CMN_CTRL_0=0x7f（全上电）, PLL_STATUS=0x60, DEC=0x2a（bootloader 残留）, 写测试回读 0x5a → **寄存器可读写，PLL 寄存器为 8 位宽**
- 0.24ms 后：CMN_CTRL_0=0x5f（bit5 清 = PLL0 下电）, PLL 寄存器全 0 → 锁失败后 disable_pll_bias 正常路径

根因链（代码层确认）：
1. dsi_10nm_phy_enable() 写 CMN_PLL_CNTRL=0x00（assert PLL core reset）
2. host_power_on → clk_set_rate 写 DEC/FRAC/init_val —— 被 reset 屏蔽，写入丢失
3. vco_prepare 释放 reset（PLL_CNTRL=0x01）→ 寄存器被清空
4. vco_prepare 内 dsi_pll_10nm_vco_set_rate(hw, vco_current_rate, 0) 因 rate==vco_current_rate **early-return**，配置从未重写
5. lock 检查 COMMON_STATUS_ONE bit0 永远 0
- DEC=0x2a 与目标频率（1639.9MHz，应 frac≈0x69）不符 → 证实读到的是 bootloader 残留而非我们的配置
- 已核对：mainline DTS dsi_pll reg=0xae94a00 与 vendor 完全一致，地址无错
- 已核对：init_val 39 个偏移与下游宏全部一致

修复 v2（patch_lagoon_pll_v2.py）：
A. 释放 reset 后强制重写整份配置（临时清 vco_current_rate 绕过 early-return）
B. lock 超时 5ms → 20ms（band-select 校准余量）
C. lock 失败时打印 DEC/FRAC_L/M/H/OUTDIV/GAIN

配套：build-gauguin.sh 已接入 v2（幂等），产物 boot-lagoon2.img

### 2026-12-12 v2 上机结果分析 + v3 探针
v2 日志关键矛盾：vco_prepare 返回耗时 <0.2ms，但 lock 超时已改为 20ms，且无任何错误打印
→ 推断未走到 lock 等待，最大嫌疑 pll_10nm->vco_current_rate == 0：
  - set_rate(hw,0,0) 命中 rate==current 直接 return 0
  - v2 重写块 if (vco_current_rate) 被整块跳过 → 配置从未写入
- 另确认：0.845416 读到 CMN=0x7f/PLL_STATUS=0x60/DEC=0x2a（仍是 bootloader 残留），0.2ms 后变 0x5f（disable_pll_bias 正常路径）
v3 改动（patch_lagoon_pll_v3.py）：
  1. 入口打印 cur 值；cur==0 时兜底 clk_hw_get_rate(hw) → min_pll_rate
  2. set_rate 后打印 rc/DEC/FRAC_L/OUTDIV
  3. start PLL 后打印 CMN/DEC
  4. lock 改为显式 20×1ms 轮询，每次打印 status/DEC/FRAC_L/CMN
- 产物 boot-lagoon3.img（11:41）

### 2026-12-12 v3 上机结果：PLL 锁定成功（重大突破）
日志（note9proLinux01.txt）关键：
- probe 期 0.568：cur=0 → 兜底 clk_hw_get_rate=1000000000（PMOS/min_pll_rate?），PHY 未上电，20 次轮询全 0（预期噪声）
- 真正 pre_enable 0.807：cur=1639912353，set_rate rc=0 DEC=0x2a FRAC_L=0xfe，start CMN=0x7f
- **poll[0] status=0x00000011 → bit0=1，PLL 锁定成功！** 4 次 prepare 全部 poll[0] 即锁定
- 但每次 prepare 成功后，下一次 prepare 开头 CMN 已变 0x5f（disable_pll_bias）→ 锁定后被立即 unprepare
结论：PLL/PHY 链路已打通。新问题在"prepare 成功后立即被关闭"的 clk 生命周期/回滚路径
嫌疑（待完整 dmesg 确认）：
1. msm_dsi_host_power_on 中 pinctrl_pm_select_default_state 失败 → fail_disable_clk → link_clk_disable（正好 4 次）
2. dsi_ctrl_enable / dsi_timing_setup 失败
3. 面板 prepare 失败（nt36672c_csot_on 初始化命令超时 → "Failed to initialize panel"）
以上三类错误信息均不含 "pll|dsi" 关键字，被用户的 grep 过滤掉
已请用户执行：dmesg | grep -vE "DSI_PLL_DBG|DSI_PHY_DIAG|Fixed dependency" | tail -80

### 2026-12-12 面板驱动型号错配（新发现）
- tail -80 的完整日志只覆盖 1.05s 之后，DSI/panel 活动在 0.8s，仍被截掉
- 关键发现：CONFIG_DRM_PANEL_TIANMA_NT36672C is not set —— 天马驱动从未编入内核
- ABL cmdline 硬证据：msm_drm.dsi_display0=qcom,mdss_dsi_j17_36_02_0a_dsc_video → j17_36 = 天马
- 当前 DTS panel compatible = csot,nt36672c → 型号错配（CSOT 序列用在天马屏上）
- 已排除：lane 配置（FP4 同 SoC 用默认 0x21/0x84 且工作，我们的 PHY 节点与 FP4 一致）
修复：
  1. scripts/config 启用 DRM_PANEL_TIANMA_NT36672C（保留 CSOT）
  2. DTS compatible → tianma,nt36672c（已同步到 patches/）
  3. build-gauguin.sh 增加天马选项启用与断言（防止 config 覆盖丢失）
  4. 产物 boot-lagoon4.img（11:48），Image 含 tianma 驱动、DTB compatible 已确认
待验证：v3 上执行 dmesg | sed -n "/bound ae94000/,+40p" 确认是否 "Failed to initialize panel"

### 2026-12-12 ★ 里程碑：显示链路完全打通 ★
验证结果（v4 天马驱动 + v2 PLL 修复）：
- 屏幕显示 "MAINLINE-OK-12345"（echo 到 /dev/tty0）→ 内核 DSI 驱动在画
- 背光亮度可调（/sys/class/backlight/backlight）→ 背光驱动受控
- DRM: status=connected, enabled=enabled, modes=1080x2400
- 无 panel 初始化错误；仅 probe 期 PLL lock failed 噪声（PHY 未上电，正常）

完整修复链（按贡献顺序）：
1. 移植下游 techpack dsi_pll_init_val（41 个模拟寄存器默认值）→ PLL 具备锁定条件
2. reset-release 后强制重写配置（绕过 vco_set_rate 的 early-return）→ 配置真正生效
3. lock 超时 5ms→20ms
4. 面板驱动型号修正：CSOT → 天马（ABL cmdline j17_36_02_0a 为硬证据）
5. CFG0 分频零值防护 + recalc 回退 min_pll_rate（消除 Zero divisor）

已排除项（备查）：内核版本差异(7.2/7.3)、simple-framebuffer 冲突、GDSC 电源域、CXO、PHY runtime PM、DTS 地址错位、lane 配置

下一步：v5 干净版内核（去探针）→ 触摸（Novatek NT36672C SPI 移植）

### 2026-12-12 触摸驱动阶段一（探针版）完成
硬件参数（vendor DTS/驱动确认）：
- NT36672C TDDI，SPI（qupv3_se0 = 0x880000，mainline 侧原为 i2c0，需新增 spi0 节点）
- 引脚：SPI=gpio0/1/2(clk/mosi/miso)+gpio3(cs) function qup00；reset=gpio21；irq=gpio22
- SPI 协议：首字节 bit7=0 读 / =1 写；DUMMY_BYTES=1；set_page 写 [0xFF,addr>>15,addr>>7]
- 读数据从 rxbuf+2 开始；chip id @0x1F64E，swrst @0x3F0FE
实现：
- patches/novatek-nt36672c-spi.c：探针版（reset 时序 + 读 chip id/fw ver，不注册中断避免协议未验证时中断风暴）
- patches/apply_touch.py：幂等注入 sm6350.dtsi(spi0+pinctrl)、gauguin DTS(触摸节点+ts pinctrl)、Kconfig/Makefile
- build-gauguin.sh 已集成 2.7/6 步骤与 config 断言（SPI_QCOM_GENI / TOUCHSCREEN_NOVATEK_NT36672C_SPI）
- 产物 boot-touch1.img（12:02, 35,905,536 B），Image 含驱动与探针字符串、DTB 含触摸节点，均已校验

### 2026-12-12 触摸 touch2：修复 pinctrl -EINVAL
- touch1 现象：spi0.0 probe 失败 "error -EINVAL: Error applying setting, reverse things back"（pinctrl_bind_pins 失败）
- 已核对 gpio3 支持 qup00（qup00_groups 含 gpio0-3），故非 function 不支持
- 修复：子设备不再声明 pinctrl-0（reset/irq 由 gpiod 请求自动 mux），仅保留 reset-gpios + interrupts-extended；SPI 数据/时钟/CS 由控制器 qup_spi0_default 负责
- 同时补 spi_device_id 表（消除 "has no spi_device_id" 警告）
- 产物 boot-touch2.img（12:06）

### 2026-12-12 触摸 touch3：SPI 已通，补 SWRST 与 6 字节 ID
- touch2 结果：probe 成功，chip id ret=0 id=0x0c00（SPI 传输正常！），fw=0
- 分析：vendor 读 ID 前先 nvt_bootloader_reset() = 写 SWRST_N8(0x3F0FE)=0x69 并等 5ms，且读 7 字节（ID 在 buf[1..6]）
- 我们的探针只做 GPIO 复位，未让芯片进 bootloader，读到的 0x0c00 可能是残留/非完整 ID
- touch3 改动：新增 nvt_write_addr()；probe 中 GPIO reset → 写 0x3F0FE=0x69 → msleep(5) → 读 6 字节 ID 并打印
- 产物 boot-touch3.img（12:12）

### 2026-12-12 触摸 touch4：完整 input 驱动（协议全部确认）
chip id 验证：读得 [0c 00 00 72 66 03]，与 vendor trim_id_table 条目
  {.id={0x0C,0xFF,0xFF,0x72,0x66,0x03}, .mask={1,0,0,1,1,1}} 完全匹配
  → mmap = NT36675_memory_map，EVENT_BUF_ADDR=0x22D00，FWINFO=+0x78，握手=+0x51
report 协议（vendor nvt_ts_work_func）：POINT_DATA_LEN=65，每指 6 字节（pos=1+6*i）
  id=byte>>3（1..10），status=byte&7（1=down,2=move）
  x=(b1<<4)|(b3>>4)，y=(b2<<4)|(b3&0xF)，w=b4，p=b5
实现（patches/novatek-nt36672c-spi.c）：
  - 完整 SPI 传输 + set_page/write_addr/read_block/fwinfo
  - probe: GPIO reset → SWRST 0x69 → 校验 trim ID → 注册 input（MT-B 10 指 1080x2400）→ threaded irq（gpio22 下降沿）
  - irq: 读 65+1 字节 → 解析报点 → input_sync → 握手（0x22D51 写 0）
产物 boot-touch4.img（12:14）

### 2026-12-12 触摸 touch7：定位中断不触发根因
touch6 结果：
- fw 读到 0x93（与上次 0x01 不一致，FWINFO 在不同模式下的值不同，不影响）
- report dump ret=0: 00 6e 3c ... → 首字节 0x00 表示当前无触摸点（正常，非垃圾）
- **irq 131 注册成功、msmgpio 22 Edge，但 /proc/interrupts 计数恒为 0（触摸时也不增长）**
根因：gpio22 从未被配置为输入（没人 request 该 pin），复位默认态下无输入使能 → 电平无变化 → 无中断边沿
修复（touch7）：
- DTS 触摸节点增加 irq-gpios = <&tlmm 22 GPIO_ACTIVE_LOW>
- 驱动 devm_gpiod_get_optional("irq", GPIOD_IN) 请求该引脚（自动 mux 为 GPIO + 设为输入）
- 仍用 interrupts-extended 的 IRQ_TYPE_EDGE_FALLING
产物 boot-touch7.img（12:31）

### 2026-12-12 触摸 touch8：芯片停在 bootloader 的根因
touch7 结果：gpio22 已配为输入，但中断计数仍为 0
根因：probe 用 SWRST 0x69 进入 bootloader 读 trim ID 后，**没有让 MCU 回到 normal 模式**
vendor 三个复位命令语义（nt36xxx.c）：
  0x55 = nvt_sw_reset（软复位，msleep 10）
  0xAA = nvt_sw_reset_idle（回 idle/normal 模式，msleep 15）
  0x69 = nvt_bootloader_reset（进 bootloader，mdelay 5）
修复（touch8）：读 ID 校验通过后写 0xAA → msleep(50) → 握手清 fw status → 打印 gpio22 电平（验证中断线）
产物 boot-touch8.img（12:35）

### 2026-12-12 触摸 touch9：中断触发方式由边沿改为电平
touch8 结果：
- `irq line level after normal-mode reset: 1`（GPIO_ACTIVE_LOW → 物理低电平，芯片确实把中断线拉低了）
- `131: ... msmgpio 22 Edge  novatek-nt36672c` 计数仍为 0
根因判断：芯片在 request_irq 之前就已把线拉低（复位后即有 pending 事件），
之后线一直保持低电平 → 永远不会再出现下降沿 → Edge 触发永远不命中
修复（touch9）：
- apply_touch.py: `interrupts-extended = <&tlmm 22 IRQ_TYPE_LEVEL_LOW>`
- 驱动: `IRQF_ONESHOT | IRQF_TRIGGER_LOW`，日志改为 `irq %d registered (level-low)`
- probe 顺序调整：先手动 dump 一次 report（持锁读 + 握手清 pending），再 request_irq
  → 若握手成功清线，注册后计数应保持 0 直到真正触摸；若握手清不掉，注册瞬间就会触发（同为有效信息）
- 清理上一版误留的重复 dump 代码块（report dump 现在只出现一次）
备份：patches/novatek-nt36672c-spi.c.bak9
产物 out/boot-touch9.img（12:46）
验证要点：
    dmesg | grep -i novatek        # 看 dump 内容 + irq registered (level-low)
    grep novatek /proc/interrupts  # 触摸屏幕时计数应增长
    timeout 10 cat /dev/input/event1 | od -An -tx1   # 触摸时应有事件流

### 2026-12-12 触摸 touch10：中断语义对齐 vendor（上升沿 + 引脚偏置）
touch9 结果：中断终于触发，但 `131: ... msmgpio 22 Level  novatek-nt36672c` 计数在无触摸时
也从 106786 一路涨到 263743 —— 中断风暴，说明线一直被拉低（电平触发把"空闲低"当成有效）。
根因（查 vendor 源码/dtsi 确认）：
- vendor `gauguin-sm6350.dtsi`: `novatek,irq-gpio = <&tlmm 22 0x2001>`
  0x2001 = IRQF_ONESHOT | IRQF_TRIGGER_RISING → **上升沿触发**
- vendor pinctrl `ts_int_active`: gpio22, function gpio, drive-strength 16, **bias-pull-down**
  → INT 空闲就是低电平，有报点时拉高
- vendor `ts_reset_active`: gpio21, drive-strength 16, bias-pull-up
- vendor `nvt_ts_work_func` 读完事件缓冲区**不做任何握手写**，读操作本身就是应答
  （之前的 0x22D51 握手只用于 init/ESD，与中断线无关）
修复（touch10）：
- DTS: `irq-gpios = <&tlmm 22 GPIO_ACTIVE_HIGH>`、`interrupts-extended = <&tlmm 22 IRQ_TYPE_EDGE_RISING>`、
  新增 `pinctrl-0 = <&ts_int_default &ts_reset_default>`（gpio22 下拉 16mA、gpio21 上拉 16mA）
- 驱动: `IRQF_TRIGGER_RISING`；irq handler 去掉每中断握手；按 vendor 修正多点释放逻辑
  （未上报的 slot 全部 release，原来 id==0 直接 continue 会导致抬手后指针卡住）
- 驱动: bootloader 复位后补 `nvt_write_addr(0x3F310, 0x00)` 关闭 SPI fast-read（vendor 同款）
- 驱动: 新增 `nvt_check_reset_state()` 轮询 0x22D60，打印 MCU 状态（0xA0..0xAF 为运行中）
- 驱动: 前 5 次中断打印原始报文，便于校准解析
- apply_touch.py 增加就地纠正逻辑（旧节点为 EDGE_FALLING/ACTIVE_LOW）
备份：novatek-nt36672c-spi.c.bak10、apply_touch.py.bak10
产物 out/boot-touch10.img（13:11，dtb 63884 字节）
验证：dmesg 看 `irq %d registered (edge-rising)`、`mcu reset state=0x..`；
      /proc/interrupts 计数应只在触摸时增长；`cat /dev/input/event1 | od` 应出现 03 35/03 36/03 39

### 2026-12-12 触摸 touch11：不再进入 bootloader，改为让 MCU 自己跑固件
touch10 结果：
- `irq line level: 0`（物理低电平 = 空闲，符合 vendor 的 bias-pull-down 设计）
- `/proc/interrupts` 计数 0（无触摸时正确，但也没有任何报点）
- `mcu state=0x43 (ret=-110)`，不在 0xA0~0xAF 运行区间
- report dump 仍是杂乱数据：`00 6e 2c c0 6b e0 f6 5c | f6 61 4c ac 3c b6`
结论：MCU 根本没跑固件。根因是我们在 probe 里为了读 trim ID 写了 0x69 进入 bootloader，
而 vendor 每次进 bootloader 后都会**重新烧写固件**（Boot_Update_Firmware 无条件下载）
再 `nvt_boot_ready()` + `nvt_check_fw_reset_state(NORMAL_RUN)`；我们只写 0xAA 无法让
bootloader 跳回固件，MCU 就一直停在 bootloader。
核实过的事实：
- trim ID 表 `{0x0C,0xFF,0xFF,0x72,0x66,0x03}` → NT36675_memory_map（EVENT_BUF_ADDR=0x22D00）✔
- NT36675 的 BOOT_RDY_ADDR = 0x3F10D，POR_CD_ADDR 未定义，hw_crc=2（boot_ready 只需写 BOOT_RDY=1）
修复（touch11）：
- **完全不再进入 bootloader 模式**（trim ID 与内存映射已硬编码，无需每次读）
- hw reset 之后直接轮询 MCU 状态（分级恢复，每步打印状态）：
  1. 上电复位后的状态
  2. 失败 → 写 0x55（sw reset，跑固件）+ 轮询
  3. 仍失败 → 写 0x69 + 0x3F10D=1（vendor nvt_boot_ready）+ 轮询
- 状态正常后才读 FWINFO，打印 `mcu state=0x.. fw=0x.. (ret=..)`
- 保留 fast-read 关闭（0x3F310=0）、上升沿中断、slot 释放修正、前 5 次中断原始报文打印
- 删除不再使用的 nvt_read_block()
- 复位脉冲保持历史可用顺序（高 10ms → 低 60ms），因为此前每版 SPI 都能正常应答
产物 out/boot-touch11.img（13:15）
验证：dmesg 看 `mcu state=` 是否 0xa0~0xaf；
      `grep novatek /proc/interrupts` 无触摸应保持 0，触摸时增长
备注：如果反复折腾导致触摸彻底没反应，可先刷回 Android 启动一次，
      vendor 驱动会重新烧写触摸固件，把芯片恢复到正常状态。

### 2026-12-12 触摸 touch12：移植固件下载（关键突破）
touch11 结果：
- `state 0x69 after POR` / `state 0x69 after sw reset` / `mcu state=0x69 fw=0x00 (ret=-110)`
- 0x69 正是 SWRST 命令字，fw=0x00 → 芯片一直在 bootloader，固件未运行
根因（查 vendor Boot_Update_Firmware 确认）：
**NT36672C 没有自启动固件**。每次复位后 MCU 停在 bootloader，必须由主机把 ILM/DLM
（外加 info 段）写进 SRAM、置 BOOT_RDY 后才会运行。vendor 每次开机都无条件下载固件，
所以从来没有人发现这一点。
移植内容（对齐 vendor nvt_download_firmware_hw_crc）：
1. 固件文件：~/gauguin/src/firmware/novatek_nt36672c_j17_fw01.bin（天马，139264 字节）
   → 复制到 patches/firmware/，构建时由 gen_fw_header.py 解析头部生成 C 头文件
2. 分区表（脚本按 vendor 规则解析，已核对）：
   ILM bin=0x100  sram=0x0     size=0x13607 crc=0x15FE9C6D
   DLM bin=0x18100 sram=0x27140 size=0x439F  crc=0x90FE20F8
   info 段（size=0 的跳过；最后一个 size=0xFF @sram 0x27040）
3. 驱动新增：
   nvt_write_sram()      按 4KB 分块 set_page + 写 [addr|0x80, data...]
   nvt_set_bld_crc_bank()/nvt_set_bld_hw_crc()  ILM/DLM 目标地址、长度(3字节)、golden crc
   nvt_bld_crc_enable()  0x3F30E bit7 置位（硬件 CRC 使能）
   nvt_fw_crc_enable()   RESET_COMPLETE=0 + HOST_CMD(0x50)=0xAE
   nvt_boot_ready()      0x3F10D=1（hw_crc=2 时只写这一位）
   nvt_download_firmware()  0x69 → 写全部非空分区 → crc/crc_en/boot_ready
4. probe 流程：硬件复位 → 下载固件 → 轮询 state 到 0xA0（初始化）→ 再到 0xA3（normal run）
   → 读 FWINFO 版本 → 注册 input/中断（中断仍是上升沿、读即应答）
5. xbuf 扩到 4097 字节（上传用），构建脚本 2.7 步增加固件头生成
备份：novatek-nt36672c-spi.c.bak12、build-gauguin.sh.bak12
产物 out/boot-touch12.img（13:19，36036608 字节）
验证：dmesg 期望看到 `mcu state=0xa3 fw=0x.. (ret=0)`；
      触摸时 /proc/interrupts 增长、dmesg 出现 "irq report:" 原始报文

### 2026-12-12 触摸 touch12 结果 + touch13：坐实固件假设，加轮询定位
touch12 结果（重大进展）：
`novatek-nt36672c-spi spi0.0: mcu state=0xa3 fw=0x10 (ret=0)`
→ 固件下载成功，MCU 进入 normal run（0xA3）。确认"芯片无自启动固件、必须主机上传"这一判断正确。
遗留问题：中断计数仍为 0、没有报点、cat event1 无数据。
剩余两种可能：
  A. 芯片根本没产生报点（扫描未启动 / 固件配置问题）
  B. 芯片有报点，但 INT 线没到 SoC（引脚/mux 问题）
touch13 的定位手段：
1. nvt_read_fw_info()：按 vendor nvt_get_fw_info 读 17 字节 FWINFO，
   打印 fw/补码/校验(ver+~ver==0xFF)/x_num/y_num/分辨率/fw type
   → 若校验为 0，说明我们 SPI 读的字节对齐有误（那么所有报点解析都不可信）
2. 轮询后备 nvt_poll_work()：每 20ms 主动读一次事件缓冲区，
   内容变化才上报（memcmp 去重），日志前缀 "poll report:"
   → 轮询有数据 = 芯片正常，问题在 INT 线；轮询也没数据 = 芯片不扫描
3. 中断处理重构为 nvt_read_report() + nvt_process_report()，与轮询共用解析逻辑，
   日志前缀区分 "irq report:" / "poll report:"
4. 去掉每中断握手（vendor 中断处理只读不写），删除 nvt_handshake()
5. 增加 nvt_remove() 取消轮询工作；spi_set_drvdata 保存私有数据
产物 out/boot-touch13.img（13:23）
验证：dmesg 看 `fw ver=0x10 ~0xef ok=1` 是否 ok=1；
      手指按住屏幕滑动，看是否出现 irq/poll report 行

### 2026-12-12 触摸 touch13 结果 + touch14：芯片跑起来了但不扫描
touch13 结果：
- `fw ver=0x10 ~0xef ok=1 x=16 y=36 max=1080x2400 type=0x01` → SPI 读完全对齐，固件配置正确
- `mcu state=0xa3` → 触摸固件在正常运行
- 但事件缓冲区始终是"无触点"态（id 字节全 0xff），poll 只在 1.20s/1.25s 变化过两次，之后不再变化
- 中断计数 0。由于厂商设计是"空闲低、报点拉高"，没有报点自然就没有中断
结论：问题不是驱动/协议，而是**触摸固件没有开始扫描或没有产生报点**。
排查过：trim 映射、EVENT_BUF_ADDR、报告长度、字节对齐、面板型号判定
（vendor 用 cmdline `msm_drm.dsi_display0=qcom,mdss_dsi_j17_36_02_0a_dsc_video`
 → tp_vendor 0x46/display-maker 0x36 → fw01 天马），fw01 选择正确。
touch14 的三项验证：
1. 复位极性自检：改为 vendor 顺序（先低 10ms 再拉高 60ms），复位后先 ping；
   若高电平下芯片不响应，自动回退为低电平并打印 `answer with reset low: 0`
2. 健康日志 `health: state=.. fw=..~.. ok=.. int=.. reports=..`
   每秒一次、持续 6 秒 → 可判断固件是否被后续显示初始化复位掉、INT 线是否曾拉高
3. 2 秒时若仍无任何报点，执行一次 vendor 唤醒路径 0xAA（sw_reset_idle）并打印健康日志
产物 out/boot-touch14.img

### 2026-12-12 触摸 touch14 结果 + touch15：固件常驻运行但不报点
touch14 结果：
- 没有出现 "answer with reset low" → 复位高电平下芯片即正常应答，**vendor 极性（结束高）确认可用**
- `health: state=0xa3(0) fw=0x10~0xef ok=1 int=0 reports=2` 连续 6 次（1 秒间隔）
  → 固件一直正常运行，未被后续显示初始化复位；INT 线从未拉高；缓冲区只在开机时变过两次
- 0xAA 唤醒尝试无效
额外排查：
- vendor 面板 on-command 与 mainline 天马驱动逐条对比（cmp_panel_cmds.py）：
  差异都是 gamma/CABC 等显示参数，**没有任何触摸相关的 DSI 指令** → DSI 侧不用再查
- vendor 判定面板型号：cmdline `j17_36_02_0a` → tp_vendor 0x46/display-maker 0x36 → fw01 天马，
  我们用的是 fw01，选择正确
- 事件缓冲区 6 字节一组的结构正确（第 0/6/12 字节为 id 字节，均为 0xff = 无触点），
  payload 字节残留旧值 → 说明固件写的是"无触摸"帧
touch15 的新手段（为拿到确定结论）：
1. 新增 sysfs `report` 属性：随时读取当前 65 字节事件缓冲区 + 每指 id/status
   用法：按住屏幕时 `cat /sys/devices/platform/soc@0/8c0000.geniqup/880000.spi/spi_master/spi0/spi0.0/report`
   → 按住有手指时若 id 变成 1..10，说明只是解析问题；若仍全 0xff，说明固件看不到触摸
2. 报点日志改为完整 65 字节十六进制 dump（print_hex_dump，前 6 次变化）
3. 去掉无效的 0xAA 唤醒尝试
产物 out/boot-touch15.img

### 2026-12-12 触摸 touch16：验证固件变体 + 原始电容数据
touch15 结果（关键）：
按住屏幕与空闲时两次 `cat .../report` 输出**完全一致**，slot id/status 全为 31/7：
raw 里每 6 字节的第 1 字节恒为 0xff（id=31），payload 保持不变
→ 固件每帧都在写"无触摸"帧，但**传感器感觉不到任何东西**（不是解析问题，也不是中断问题）
推论方向：① 固件变体不对 ② 触摸模拟前端没有信号（供电/传感器配置/扫描未启动）
touch16 双重验证（一次刷机测两件事）：
1. 改用 CSOT 固件 fw02 构建（构建脚本新增 FWBIN 环境变量，默认仍 fw01）
   → 若 fw02 下触摸正常，说明面板触摸端是华星，vendor 的 cmdline 判定不可靠
2. 新增 sysfs `rawdata`：直接读 RAW_PIPE0(0x24000) / DIFF_PIPE0(0x20C60)
   的原始电容数据（16x36x2 字节，64 字节分块避免跨 128 字节页回绕）
   → 手指按住时数值若变化 = 模拟前端正常，问题在固件判定阈值/配置
   → 数值恒定 = 传感器根本没被驱动（供电或扫描使能问题）
用法：
  cat .../spi0.0/report     # 事件缓冲区（id/status）
  cat .../spi0.0/rawdata    # 原始/差分电容
产物 out/boot-touch16-csot.img

### 2026-12-12 触摸 touch16 结果 + touch17：主机就绪握手
touch16（fw02/CSOT 固件）结果：
- `fw ver=0x12 ~0xed ok=1 x=18 y=36` → 换成 fw02 后传感器矩阵从 16x36 变成 18x36，
  说明固件确实换掉了，但触摸依然无报点（slot 仍全 31/7）
- `rawdata` 读到真实电容值：raw 12291 17923 7171 ...，diff 768 1280 1024 ...
  → **模拟前端在工作、有真实扫描数据**，不是供电或传感器没驱动
- 两次 report 的载荷字节与 fw01 时高度相似 → 该区域在无触摸时基本不被固件改写
结论：芯片在扫描、有电容数据，但固件的"触摸判定/上报"没有启动。
新线索：vendor nt36xxx_ext_proc.c 里
  NORMAL_MODE = 0x00，HANDSHAKING_HOST_READY = 0xBB
  nvt_change_mode(NORMAL_MODE) = 写 HOST_CMD(0x50)=0x00 + 写 HANDSHAKE(0x51)=0xBB
这是 vendor 在测试流程结束后"恢复正常模式"用的唯一握手，可能是固件开始上报的前提。
touch17 改动：
1. 固件下载并进入 normal run 后，追加 nvt_host_ready()：HOST_CMD=0x00 + HANDSHAKE=0xBB + msleep(20)
2. sysfs `report` 增加 eventmap 区域（0x22D50..0x22D7F）十六进制 dump
   → 一次可看到 host cmd(0x50)、握手(0x51)、复位状态(0x60)、固件信息(0x78)
3. 固件回到 fw01（天马，cmdline 判定）
产物 out/boot-touch17.img
待用户补充的关键数据：rawdata 在"手指按住"与"空手"两种状态下的数值对比
（若按住时 raw/diff 明显变化 → 扫描正常，问题在固件上报门槛）

### 2026-12-12 触摸 touch17 结果 + touch18：用内存差分定位固件是否在扫描
touch17 结果：
- `rawdata` 两次（含按住）输出完全相同：14851 23299 16387 ...（一项不变）
- `report` 两次完全相同，slot 仍全 31/7
- `eventmap: 00 bb 00 00 ... a3 0c ... 10 ef ...`
  → 0x50(host cmd)=0x00，0x51(握手)=0xbb **没有被固件清除**，
    0x60(状态)=0xa3，0x78/0x79=0x10/0xef（固件信息校验通过）
结论：0xBB 握手没有被固件消费；rawdata 数值完全不变，说明它是**静态内存**而不是实时扫描结果，
因此"模拟前端工作"这个结论目前不成立。固件在跑，但没有任何可观测的实时写入。
touch18 新增内存差分工具（决定性诊断）：
  echo "0x20000 0x10000" > /sys/.../spi0.0/scan
  读同一段 64KB 两次（间隔 100ms），打印所有变化的字节和变化总数
  → 若空手时有变化：固件在写某些区域（可定位到真实事件缓冲区/扫描结果）
  → 若按住时有变化：触摸数据确实存在，只是不在我们读的地址
  → 若完全无变化：固件主循环停滞（扫描/上报都没跑）
用法要点：
  1) 空手执行一次 scan；2) 按住屏幕不放再执行一次；3) 对比 dmesg 输出
产物 out/boot-touch18.img

### 2026-12-12 触摸 touch18 结果 + touch19：延迟重下载固件
touch18（内存差分）结果：
  scan 0x20000+0x10000: 0 bytes changed   （空手）
  scan 0x20000+0x10000: 0 bytes changed   （按住手指）
  scan 0x22d00+0x100:   0 bytes changed
→ 100ms 内固件对 64KB 内存**没有任何写入**，连事件缓冲区状态都不更新。
  结合 0xBB 握手未被清除，判断固件的周期扫描主循环没有运行。
新假设（来自 vendor 流程）：Android 里触摸固件是在**亮屏后的 resume 里重新下载一次**才真正开始扫描，
而我们的下载发生在 DRI/面板 enable 之前。这正是"状态正常但主循环不跑"的合理解释。
touch19 改动：
- 去掉无效的 0xBB"主机就绪"握手（固件不消费该字节，保持与 vendor 一致）
- poll 工作中加入**延迟重下载**：开机约 5s 后开始，间隔 6s，共重试 3 次
  每次：硬件复位 → 重新下载固件 → 等待 normal run → 打印 `bring-up retry N: state=.. ret=..`
- 重下载期间触摸驱动仍保持注册，poll 每 20ms 读缓冲区，一旦有变化立即打印
预期：若显示初始化早于固件启动是问题根源，第 1~3 次重试后应出现 poll report / 中断计数增长
产物 out/boot-touch19.img

### 2026-12-12 触摸 touch19 结果：触摸打通！（里程碑）
touch19 结果（决定性）：
  [7.515] bring-up retry 1: state=0xa3 ret=0
  [7.655] irq report (full buffer):
  [8.715] health: ... int=0 reports=108
  /proc/interrupts: 131: 4257 ... msmgpio 22 Edge novatek-nt36672c
  report: slot id/status: 2/2 ... → 真实触点（id=2, status=2 移动）
  raw 数据 00 12 1b 50 93 11 01 ff ff...(x=(0x1b<<4)|(0x50>>4)=437, y=(0x93<<4)|(0x50&0xF)=2352)
  eventmap: 00 00 00 00 ... 0x51(握手) 已被固件清零
结论：**触摸固件必须在显示点亮之后再下载一次，才会进入扫描主循环**
（对应 vendor 在 resume 路径重新下载固件的做法）。中断线本身完全正常。
touch20 收尾改动：
- 重试条件改为 `!report_count`：一旦有报点立即停止重试，不再干扰使用
- 首次重试提前到约 2s，间隔 4s，最多 5 次
- 完整缓冲区 dump 从 6 次减少到 2 次，降低 dmesg 噪声
产物 out/boot-touch20.img
待办：验证坐标方向（四角测试）→ 接入 Wayland（Weston/sway）+ libinput

### 2026-12-12 触摸 touch20 结果 + touch21：重试时机回退到已验证窗口
touch20 结果：四次 report 全部 slot 31/7、event1 无事件（触摸未生效）
分析：touch20 把首次重试提前到约 2s，很可能在面板初始化完成之前就做了硬件复位 + 固件下载，
      反而破坏了显示初始化/固件启动条件；touch19 成功的那次重试发生在 7.5s。
touch21 改动：
- 重试时机改回 6s 与 12s 两次（touch19 有效窗口），有报点即停止
- next_retry 初值设为 300 tick（6 秒）
产物 out/boot-touch21.img
需要用户提供：dmesg | grep -i novatek（确认 bring-up retry 是否执行、state 值）
            以及屏幕当前是否有画面

### 2026-12-12 touch21 结果 + touch22：重试判据 bug 修复
touch21 结果：dmesg 里**完全没有 bring-up retry 行**，health 到 8.4s 为止 reports=2、touches 未打印
根因：重试条件写的是 `!ts->report_count`，而 report_count 统计的是"缓冲区变化次数"，
      开机时那两次噪声变化就已让它变成 2 → 条件恒假，重试从未执行（touch20 同样问题）
修复（touch22）：
- 新增 touch_events 计数（只在 finger_cnt > 0 时自增），重试判据改为 `!ts->touch_events`
- health 日志增加 touches 字段，便于区分"有变化"和"真触点"
- health 采样改为每 5 秒一次、覆盖前 30 秒（重试发生在 6s/12s，需要观测到）
产物 out/boot-touch22.img

### 2026-12-12 touch22 结果：触摸稳定可用（Bronze 里程碑达成）
- `bring-up retry 1: state=0xa3 ret=0`（8.69s），retry 2（16.18s）前已检测到触点故后续不再干扰
- /proc/interrupts: 上升沿中断正常计数（1063）
- `report` 出现真实触点：slot 1/2，raw `00 0a 31 89 da 13 01 ...`
  → id=1, status=2（移动），x=(0x31<<4)|(0xda>>4)=797，y=(0x89<<4)|(0xa)=2202
- `/dev/input/event1` 有完整事件流：
  `03 00 35 00 1c 03`=ABS_MT_POSITION_X 796，`03 00 36 00 9b 08`=ABS_MT_POSITION_Y 2203…
  → evdev 层的 MT-B 上报正确
结论：**显示 + 触摸（含中断与 evdev）全部打通**，坐标落在 0..1079 / 0..2399 范围内
待确认：四角方向是否正确（x/y 是否需交换或翻转）
下一步候选：Wayland（weston DRM + pixman）/ 直接 Android 化（binder+dmabuf+Waydroid）

### 2026-12-12 手机跑 Ubuntu：rootfs 制作（weston + systemd）
环境问题：WSL 内 HTTPS 全部超时，根因是 Windows 代理的 fake-ip（默认路由 198.18.0.2）。
  修复：删除 eth0 默认路由，改走真实网卡 eth3（192.168.0.1）；DNS 改 223.5.5.5。
  （WSL 重启后失效，脚本 scripts/setup-binfmt.sh 里会重新应用）
按用户要求把下载放到 Windows 侧，WSL 只做离线安装：
1. Windows 下载 arm64 Packages 索引（main/universe/updates，共 25MB）到 wayland-pkgs/
2. scripts/resolve_debs.py 离线解析依赖闭包（不执行 arm64 代码）
   → systemd systemd-sysv udev weston fonts-dejavu-core evtest iproute2 dbus 共 271 包 / 149MB
3. scripts/fetch-debs.ps1 用 PowerShell 7 ForEach-Object -Parallel 16 线程下载 .deb
4. WSL 注册 aarch64 binfmt（qemu-user-static）+ chroot 离线 dpkg -i 两次 + dpkg --configure -a
   踩坑：printf 直接输出 \x00 被内核截断，magic 变成"匹配所有 ELF"，连 sudo/bash 都 ELOOP，
        导致 WSL 无法执行任何程序 → wsl --shutdown 清除；改为 printf %s 传字面转义 + 内建自校验
   踩坑：dpkg 前端锁残留导致首轮安装全部失败 → 清理 lock-frontend/lock 后重装成功
5. 配置（scripts/configure-ubuntu-rootfs.sh）：root 密码 gauguin、hostname gauguin、
   fstab /dev/sda35、systemd-networkd(usb* 双网段)、serial-getty@ttyGS0 自动登录、
   weston.service（LIBSEAT_BACKEND=builtin + --backend=drm --renderer=pixman --tty=1）
6. mke2fs -F -t ext4 -d root 生成 4GB 镜像（实际占用 1.0GB）
7. initramfs-init：switch_root 前 `kill -9 -1` 释放串口，避免与 rootfs 的 getty 抢 ttyGS0
产物：
  out/boot-ubuntu1.img（36,036,608 B）
  out/rootfs-ubuntu-weston.img（4GB ext4，Ubuntu 24.04.3 + systemd 255 + weston 13.0.0）
刷入：fastboot flash boot boot-ubuntu1.img
      fastboot erase userdata        # 必须，否则 JBD2 journal 残留
      fastboot flash userdata rootfs-ubuntu-weston.img

### 2026-12-12 Ubuntu rootfs 改为 USB 网络投送（不再刷 4GB 镜像）
用户提出：开机后用 USB 网络传到设备上（避免 fastboot 传 4GB）。
可行性确认（busybox applet 实测，用 qemu-aarch64-static --list）：
  有 nc / dd / gunzip / wget / sha256sum / mount / sync / reboot（无 mkfs.ext4、无 tar）
方案：ext4 镜像在 PC 侧做好并压缩，设备端 gunzip 直接写分区
- gzip -1 压缩 4GB 稀疏镜像 → out/rootfs.img.gz 478MB（20 秒）
- SHA256 858b523ea641713a2895043802efe19795735de53d8b29eecec32d815c241e54
- 新增 scripts/send-rootfs.ps1：PowerShell TcpClient 推送，带进度/速率
流程：
  fastboot flash boot boot-ubuntu1.img
  fastboot erase userdata        # 必须，否则 initramfs 会直接 switch_root 进旧 rootfs
  fastboot reboot
  设备: nc -l -p 8000 > /dev/shm/rootfs.img.gz
  PC  : powershell -File scripts/send-rootfs.ps1
  设备: sha256sum /dev/shm/rootfs.img.gz   # 与上面比对
        gunzip -c /dev/shm/rootfs.img.gz > /dev/sda35
        sync; reboot -f
另有备选：out/rootfs-ubuntu-weston.img（4GB 原始镜像，仍需 fastboot 刷 userdata）

### 2026-12-12 保留 userdata：loop 文件式根系统（用户选方案1）
需求：不清 userdata，把 Ubuntu 作为文件放在里面，启动时 loop 挂载。
改动：
1. initramfs-init rev6：
   - 先挂载 /dev/sda35 到 /data（rw）
   - 若存在 /data/ubuntu.img → losetup /dev/loop0 → mount → switch_root
   - 不存在则停在 initramfs shell，并打印 df -h /data 与投送命令
   - 不再自动切进旧 rootfs（避免挡住投送）
2. rootfs 的 /etc/fstab 改为：tmpfs /tmp + /dev/sda35→/data（nofail）
   → 新系统里仍能访问 userdata 原有数据，根文件系统由 loop 提供
3. 镜像缩到 2GB（内含 1GB 空闲，可后续 truncate + resize2fs 扩容）
   busybox dd 无 conv=sparse，所以按实际大小占用
产物：
  out/boot-ubuntu2-loop.img（36MB）
  out/ubuntu-rootfs-2g.img.gz（469MB，SHA256 ff350673f6d22f33f575dce8eeeb930f93fdf3ef8a67b406ea87ee5801a9f7b4）
流程：刷 boot（不擦 userdata）→ 进 initramfs（telnet 23 端口仍可用）→
     nc 收包 → gunzip 写到 /data/ubuntu.img → sync → reboot -f

### 2026-12-12 telnet 失效原因 + userdata 未挂载诊断（boot-ubuntu3）
用户反馈：telnet 一直不能用（进去什么都没有、过一会自动退出）；df -h /data 提示 can't find mount point
分析：
1. telnet 侧：initramfs 的 nc shell 是管道接 socket，没有伪终端（busybox 无 telnetd），
   因此无回显、无法跑交互程序；原 fifo 写法在客户端断开后还会错乱，表现为自动退出。
   改为 nc -lk -p 23 -e /bin/sh（busybox 1.38 支持 -lk/-e），稳定性提升但仍无回显。
   实际操作统一用串口（XCOM 一直正常）。
2. /data 不存在：当前运行的很可能是旧 init（rev5 只把 sda35 挂到 /newroot 再 umount），
   或 ext4 挂载失败。新 init 增加诊断：先 ls -l /dev/sda3*，再不带 2>/dev/null 挂载，
   直接打印内核错误；失败时给出 dd 直写分区的备选命令。
产物 out/boot-ubuntu3-loop.img（36,036,608 B）

### 2026-12-12 telnet 真正修复（consolehub）+ userdata 挂载诊断
用户提供《串口与telnet实现说明.md》（k50v1 移植经验），核心结论：
  一个 shell 三个窗口 —— 在 pty 上起唯一 shell，输出广播、输入汇聚；
  busybox 没有 telnetd，nc 接 socket 必然无回显/无 job control，且 fifo 写法会自己退出。
按该设计为 gauguin 实现 patches/consolehub.c（静态 aarch64，668KB）：
  - posix_openpt + grantpt/unlockpt，fork 后 setsid + TIOCSCTTY + dup2，exec /bin/sh -i
  - 监听 :23，最多 8 个并发客户端，poll 单循环
  - 连接时发 IAC WILL ECHO / WILL SGA / DO SGA，并 telnet_filter() 过滤 IAC 协商
  - shell 退出自动重建 pty 并 respawn
  - build-gauguin.sh 第 5 步用 aarch64-linux-gnu-gcc -static 编译进 initramfs/bin/
  - initramfs-init 改为启动 /bin/consolehub（替代原 nc -lk）
userdata 问题：日志确认 sda:sda1..sda35 存在（sda = 127GB UFS LUN0），
  因此 /data 缺失是"挂载失败"或"仍在旧 init"。init 已加诊断：
  ls -l /dev/sda3*、不带 2>/dev/null 的挂载错误、挂载成功后 df -h /data
产物 out/boot-ubuntu4-telnet.img（36,339,712 B）

### 2026-12-12 userdata 诊断升级：init 日志写入 kmsg（boot-ubuntu5）
用户提供 dmesg（内核 #41，boot-ubuntu4）。分析：
- 内核日志里**没有任何 EXT4 挂载记录**，说明 init 里的 mount /dev/sda35 没有成功
- 但 init 的 echo 只走 /dev/console，用户的 dmesg 捕获不到，因此看不到失败原因
- 已确认：init 语法通过（busybox sh -n）、consolehub 已在 initramfs/bin 内、
  sda1..sda35 分区表正常（sda = 127GB UFS LUN0）
改动（boot-ubuntu5-diag）：
- init 顶部定义 log()：echo 到串口的同时写 /dev/kmsg
  → 所有 init 诊断都能用 `dmesg | grep initramfs` 看到
- userdata 段改为显式判断：设备是否存在、mount 的 rc、df 结果、失败提示
- consolehub 启动/缺失也写入 kmsg
产物 out/boot-ubuntu5-diag.img（36,339,712 B）
下一步：用户回传 dmesg | grep initramfs，据此决定修文件系统还是走 dd 直写

### 2026-12-12 找到 /data 挂载失败根因：f2fs 是模块（boot-ubuntu6）
dmesg（init 日志已进 kmsg）显示：
  initramfs: device: brw 259,61  /dev/sda35
  initramfs: mount /dev/sda35 -> /data rc=255
且内核没有任何 EXT4 错误 → 说明不是 ext4 校验失败，而是"文件系统类型不可用"
检查 .config：CONFIG_F2FS_FS=m —— f2fs 被编译成模块，initramfs 里没有模块，
而安卓 userdata 默认是 f2fs，所以必然挂不上。
改动（boot-ubuntu6-f2fs）：
1. build-gauguin.sh 配置阶段改为 --enable F2FS_FS --enable F2FS_FS_XATTR，并断言 =y
   → 内核内置 f2fs（编译日志可见 fs/f2fs 被编入 built-in.a）
2. init 增加文件系统识别与多类型尝试：
   - 打印超级块特征 sb@0x400（f2fs 魔数 10 20 f5 f2）与 sb@0x438（ext4 53 ef）
   - 依次尝试 mount -t ext4 / f2fs / auto，每个 rc 都写入 kmsg
3. 网络诊断：把每个 usb* 网卡的 IPv4 写入 kmsg（排查 telnet 连不上）
产物 out/boot-ubuntu6-f2fs.img（37,335,040 B）

### 2026-12-12 userdata 为加密分区 → 用户决定擦除；改为"直接分区"布局（boot-ubuntu7）
dmesg（boot-ubuntu6）关键证据：
  sb@0x400: 12 56 82 b3 3d 1b d5 81 ...   （不是 f2fs 魔数 10 20 f5 f2）
  sb@0x438: 44 98 ea 59                      （不是 ext4 魔数 53 ef）
  mount ext4/f2fs/auto 全部 rc=255
→ userdata 整块是安卓元数据加密后的密文，没有文件系统头，当前环境下不可读、也不可保留为可用状态
用户决定：擦除 data，Ubuntu 直接占用该分区
改动：
1. rootfs 的 /etc/fstab 只保留 tmpfs /tmp（根就是分区本身，不能再挂 /data）
2. initramfs-init 支持两种模式：
   模式A：/data/ubuntu.img 存在 → loop 挂载（保留分区内其它数据）
   模式B：/data/sbin/init 存在 → mount -o move /data /newroot → switch_root（直接分区）
   两者都失败则停在 shell 并给出 dd 命令
3. 重建 2GB ext4 镜像与 gz
产物：
  out/boot-ubuntu7-part.img（37,335,040 B）
  out/ubuntu-rootfs-2g.img（2GB，fastboot 直刷）
  out/ubuntu-rootfs-2g.img.gz（469MB，网络投送，SHA256 dc4b5ae9a03c8aa09c988c0a151b39b9dfc37530c03df571d2fb615345fa306e）
网络状态：手机侧 usb0/usb1 均已配 172.16.42.1/24 与 192.168.137.2/24，
  consolehub 已在 :23 监听；telnet 连不上是 Windows 侧网卡缺少同网段地址（需设 172.16.42.2/24）

### 2026-12-12 Ubuntu 已启动成功；weston 失败根因定位 + 终端乱码修复
用户串口日志确认：Ubuntu 24.04.3 在手机上启动，ttyGS0 自动登录 root（gauguin login:）。
weston 日志关键行（/run/weston.log）：
  using /dev/dri/card1 / DRM atomic / Pixman renderer
  event1 novatek-nt36672c-touch: is tagged by udev as Touchscreen  ← 触摸被 libinput 识别
  DRM: head 'DSI-1' found, connected, 1080x2400@120.0, backlight ok
  Output 'DSI-1' enabled with head(s) DSI-1
  Loading module desktop-shell.so
  fatal: unhandled option: --tty=1        ← 唯一失败原因
weston 13 已移除 --tty 参数，service 里写了 --tty=1 导致 fatal 退出。
修复：
1. 在线（免刷机）：sed -i 's/ --tty=1//' /etc/systemd/system/weston.service
   systemctl daemon-reload && systemctl restart weston
2. rootfs 镜像同步修正：scripts/fix-ubuntu-rootfs.sh
   - weston.service 去掉 --tty=1
   - 新增 consolehub（静态 aarch64）+ consolehub.service（telnet :23），已 enable
   - /etc/bash.bashrc：bind "set enable-bracketed-paste off"、SYSTEMD_COLORS=0、SYSTEMD_URLIFY=0
   - /etc/environment 同样设置，消除串口里的 [?2004h、]8;; 转义
telnet 说明：consolehub 原本只在 initramfs；switch_root 进 Ubuntu 后不再存在。
  新镜像已内置 consolehub 服务，刷入后 telnet 172.16.42.1:23 可用。
产物（重新生成）：
  out/ubuntu-rootfs-2g.img（2GB）、out/ubuntu-rootfs-2g.img.gz（469MB）
  SHA256 83d71d92bab8753628cbc9feefefc0f6fc89343abfd274733736fbf47158db1b

### 2026-12-12 weston 桌面已上屏；中文字体与 locale 打进镜像
- 用户确认：屏幕已出现 weston 桌面（scale 问题已给 weston.ini 方案）
- 亮度：/sys/class/backlight/backlight = 2048/4095（可 echo 调整）
- 触摸：dmesg health 显示 touches=0、int=0，需要看 bring-up retry 的头部日志才能判断
- 中文显示：Ubuntu Base 无中文字体，已离线加入
  fonts-wqy-microhei(1.5MB) + fonts-wqy-zenhei(7.1MB)（dpkg-deb -x 解包），
  fc-list 已能列出 5 个 wqy 字体；locale.gen 增加 zh_CN.UTF-8 并 locale-gen 成功
  /etc/environment 设 LANG=zh_CN.UTF-8
- 镜像重建（含上一轮 weston 去 --tty、consolehub 服务、终端转义关闭）：
  out/ubuntu-rootfs-2g.img（2GB）、out/ubuntu-rootfs-2g.img.gz（487MB）
  SHA256 c4b3c3d5a7fbde61fbcaa9ff2b5d5e8696c8bce7c1c92c1d731a9a616ff3fa75

### 2026-12-12 触摸在 Ubuntu 下仍不扫描 → 改为"按结果重试"（boot-ubuntu8）
日志：retry 1 @8.84s、retry 2 @16.34s 都是 state=0xa3 ret=0，但 touches=0、int=0、reports=2
→ 固件每次都下载成功并进入 normal run，但扫描主循环没启动；
   说明"下载时机"仍落在显示未真正扫描出图的窗口（Ubuntu 下 weston 的 modeset 比 initramfs 晚）
改动（novatek-nt36672c-spi.c）：
- 新增 scanning 标志；重试条件改为 !scanning，最多 8 次、间隔 4s（覆盖到 ~34s）
- 每次重试后立即读事件缓冲区两次（间隔 120ms）：内容有变化即判定 fw 已开始扫描，停止重试
- 触点到点也会置 scanning=true（避免有触摸后还继续重置）
产物 out/boot-ubuntu8-touch.img（37,335,040 B，只需刷 boot）

### 2026-12-12 触摸确认打通（Ubuntu + weston）
用户 sysfs 读取到真实多点报点：
  slot id/status: 1/2 2/2 3/2 4/2（四指同时，status=2 移动）
  /proc/interrupts: 131: 3698 ... msmgpio 22 Edge novatek-nt36672c
说明 SPI→固件→中断→input→libinput 全链路正常；health 里 touches=0 只是因为那些日志发生在触摸之前。
判据修正：固件空闲时不写事件缓冲区，所以"缓冲区变化"不能用来判断扫描是否启动。
  改为：第一次 bring-up retry 之后，任何报点变化或触点都置 scanning=true，停止继续重置。
产物 out/boot-ubuntu9-touch.img（37,335,040 B）
备注：当前 boot-ubuntu8 也能用，只是前 ~34 秒会每 4 秒重置一次固件（可能打断触摸），34 秒后稳定。

### 2026-12-12 weston 显示确认正常（1080x2400 1:1）
用户正拍照片显示：整屏为 weston 默认壁纸（蓝灰点阵纹理），顶部面板右侧显示时钟 "Thu Oct 15 15:10"。
判断：
- 输出映射正确（壁纸铺满 1080x2400，无裁切），之前"太大/被裁"是把 weston 默认壁纸纹理误认为放大内容
- weston.ini 里强制 mode=1080x2400 + scale=1 后表现正常
- 顶部面板很细、时钟字小 → 说明确实是 scale=1（若要更大 UI 可改 scale=2）
下一步建议：点面板左端启动器看菜单/打开 weston-terminal，验证触摸点击；随后转向 WiFi/音频或 UI 打磨

---

## 2026-12-12 会话二：按用户顺序执行 —— 1) GPU 加速 2) WiFi+BT 3) 手机 UI

### 用户指令
"先做1 然后WIFI和BT一起做 然后再做3"（1=GPU 加速 Adreno 619；3=手机形态界面）

### 排查（GPU 现状）
- sm6350.dtsi 中 `gpu@3d00000` = `qcom,adreno-619.0`，但 `status = "disabled"`；zap-shader 只有 memory-region，没有 firmware-name
- 内核 catalog：`a6xx_catalog.c` 通用 619 条目（chip_id 0x06010900）用固件 `a630_sqe.fw` + `a619_gmu.bin`，zapfw=`a615_zap.mdt`，gmem 512K
- 内核配置已就绪：DRM_MSM=y、SM_GPUCC_6350=y、ARM_SMMU/QCOM_IOMMU=y、INTERCONNECT_QCOM_SM6350=y、QCOM_PAS=y
- rootfs 无任何固件目录；mesa 已有 libgallium 25.2.8 + libEGL，但缺 DRI 入口（libgl1-mesa-dri）
- 发现 pmaports 已有 `device-xiaomi-gauguin` + `firmware-xiaomi-gauguin`（维护者 DomHeadroom / Matteo Cuneo），固件来源
  https://github.com/UsrBinLuna/GauguinFirmware （从原厂提取，32KB tar）
- linux-firmware 只有 a630_sqe.fw/a630_gmu.bin，没有 a619_gmu.bin、没有任何 zap 固件 → 必须用设备提取版

### 网络（已告知用户）
- WSL 直连不稳定：默认路由被 Windows Clash fake-ip（198.18.0.2）影响，GitHub/清华时通时断；
  Windows 侧 curl 正常 → 改为"Windows 下载 + 复制进 WSL"的工作流
- 教训：手动注册 binfmt 时如果用 Python 内联写 magic 出错，会匹配所有 ELF 导致 WSL 全部程序
  "Exec format error"（连 bash 都起不来），只能 `wsl --shutdown` 恢复。之后不再用 binfmt/chroot，
  改用 `dpkg-deb -x` 直接解包 arm64 deb

### GPU 改动
1. DTS（patches/sm7225-xiaomi-gauguin.dts 与内核树同名文件，均已备份 .bak-gpu）：
   - `&gpu { status = "okay"; }`
   - `&gpu_zap_shader { firmware-name = "qcom/sm7225/gauguin/a615_zap.mdt"; }`
2. 固件解压到 `~/gauguin/patches/firmware/gauguin/`：a630_sqe.fw(32K)、a619_gmu.bin(32K)、
   a615_zap.mdt + b00/b01/b02
3. `scripts/build-gauguin.sh`（WSL 与工作区同步，备份 .bak-gpu）：initramfs 增加
   /lib/firmware/qcom/{a630_sqe.fw,a619_gmu.bin} 与 qcom/sm7225/gauguin/a615_zap.mdt+b0x
   （msm 是内建驱动，probe 早于 rootfs 挂载，固件必须在 initramfs）
4. rootfs 也放了同样的固件；解包 `libgl1-mesa-dri_25.2.8-0ubuntu0.24.04.5_arm64.deb`
   （mesa 25.x 只有 133KB 的 libdril_dri.so + dri/*.so 符号链接，msm_dri.so -> libdril_dri.so）
5. weston 改为 GPU 优先：/usr/local/bin/weston-gpu-start（先 --renderer=gl，失败回退 pixman），
   weston.service 指向它（已备份 .bak-gpu）；新增 /usr/local/bin/gpu-info 自检脚本
6. 产物：out/boot-gpu1.img（37,367,808 B）、out/ubuntu-rootfs-2g-gpu.img（2GB）
   DTB 反编译确认 gpu status="okay" 且 zap firmware-name 存在

### 待验证
刷 boot-gpu1 + rootfs-2g-gpu 后串口执行 `gpu-info`，期望 dmesg 出现 adreno 619 成功初始化、
/dev/dri/renderD128 出现、weston 日志 "GL renderer: ... freedreno"；失败时 weston 自动回退 pixman

### WiFi + 蓝牙（同一轮完成）
- 平台确认：DTS `wifi@18800000` = `qcom,wcn3990-wifi`（ath10k_snoc），默认 disabled；BT 无节点
- 上游 sm7225-fairphone-fp4.dts 参考：BT 挂 `&uart1` 的 `bluetooth` 子节点（wcn3988，gauguin 为 wcn3990）
- 供电对照来自下游 lagoon.dtsi（icnss / bt_wcn3990）：
  WiFi: vdd-cx-mx=L4A, 1.8-xo=L7A, 1.3-rfa=L2E, 3.3-ch0=L10E, 3.3-ch1=L11E
  BT  : vdd-io=L11A, xtal=L7A, core(RFA)=L2E, pa(CH0)=L10E；sw-ctrl=TLMM 69
- DTS 追加（scripts/patch_wifi_bt_dts.py，已备份 .bak-wifi）：`&wifi` 五路供电 + okay；
  `&uart1 { bluetooth { compatible="qcom,wcn3990-bt"; ... max-speed=3200000 } }`
- 内核配置改 =y：ATH_COMMON/ATH10K/ATH10K_SNOC、CFG80211/MAC80211/RFKILL、QCOM_QMI_HELPERS、
  BT/BT_HCIUART/BT_HCIUART_QCA/BT_HCIUART_SERDEV（原先是 =m，initramfs 无模块）
- 固件：
  - BT: qca/crbtfw21.tlv + qca/crnv21.bin（linux-firmware，已下载）
  - WiFi: ath10k/WCN3990/hw1.0/firmware-5.bin + board-2.bin（linux-firmware；注意目录是 hw1.0 不是 hw3.0）
  - 原厂 wlanmdsp.mbn(3.7MB)+bdwlan.bin 也已下载备用（Android icnss 用，mainline 不需要）
- 产物：out/boot-gpu-wifi1.img（42,274,816 B）、out/ubuntu-rootfs-2g-gpu-wifi.img（2GB）
- 注：BT 的 UART 假定为 QUPV3 SE1（与 FP4 同平台一致），若 dmesg 报 ttyGS/uart1 无响应再换 SE

### 教训/坑
- linux-firmware 无 a619_gmu.bin / zap / wlanmdsp，但 WCN3990 的 ath10k 固件在 `ath10k/WCN3990/hw1.0/`
- git.kernel.org plain 下载可用（Windows 侧），WSL 直连间歇性超时
- boot.img 从 37MB 增至 42MB（ATH10K 全内建 + 固件），仍远小于 boot 分区

### 第一次刷机验证（boot-gpu-wifi1 + rootfs-2g-gpu-wifi）
- GPU：成功！`renderD128` 出现、`msm_dpu bound 3d00000.gpu`、a630_sqe.fw 与 a619_gmu.bin 加载成功；
  但 weston `failed to initialize egl`（已回退 pixman）；dmesg 有
  `sm6350-gpucc sync_state() pending due to 3d6a000.gmu`（GMU 未完成 probe，待查）
- WiFi：完全没有 ath10k 日志 → 发现 `CONFIG_ATH10K_SNOC=m`（模块未装，等于没驱动）
- 蓝牙：只有 HCI UART 协议注册，无 hci0 → `CONFIG_BT_HCIUART=m`

### 根因 1：Kconfig 依赖链把 WiFi/BT 压回 =m（已修）
- `ATH10K_SNOC` 依赖 `QCOM_RPROC_COMMON`，而 `QCOM_Q6V5_PAS=m` 把它 select 成 m
  → 修法：`--enable QCOM_Q6V5_PAS`（不可见的 tristate 只能靠 select 拉高）
- `BT_HCIUART` 依赖 `POWER_SEQUENCING`（原为 m）→ `--enable POWER_SEQUENCING`
- 加了构建期断言，防止再回退

### 根因 2：ath10k 的 QMI 返回 -517（EPROBE_DEFER）
- `ath10k_snoc 18800000.wifi: failed to register wlfw qmi client: -517`
- `CONFIG_QRTR=m/QRTR_SMD=m` 未启用 → QMI 无传输层
- QRTR 的 `IPCRTR` 通道由 **modem(mpss) 的 glink-edge** 提供（rpmsg "IPCRTR" → qrtr-smd）
- 处理：
  - `CONFIG_QRTR=y / QRTR_SMD=y`
  - DTS `&mpss { status = "okay" }`（scripts/patch_modem_dts.py，备份 .bak-modem）
  - modem 固件（modem.mdt + 32 分片，~100MB）放 rootfs `/lib/firmware/qcom/`
    （太大放不进 initramfs），开机后由 `modem-start.service` 手动
    `echo 4080000.remoteproc > /sys/bus/platform/drivers/qcom_q6v5_pas/bind`
  - 服务随后等 rproc running，再 `echo 18800000.wifi > .../ath10k_snoc/bind` 触发重试
- 产物 out/boot-gpu-wifi3.img（42,610,688 B，QRTR + mpss + 内建 ath10k/hci_uart）

### 蓝牙 UART 确认
- 下游 lagoon.dtsi 有 `&qupv3_se1_4uart` → 与我们的 uart1(serial@884000) 一致
- 待查：uart1 是否 probe（等用户 dmesg）

### GPU 打通（weston GL renderer: FD619）
- 第一次 EGL 失败原因：`MESA-LOADER: libLLVM.so.20.1: cannot open shared object file`
  rootfs 的 libllvm20 状态是 `install ok not-installed`（只有 dpkg 记录，文件没装）
- 修复：解包 `libllvm20_20.1.2-0ubuntu1~24.04.3_arm64.deb`（libLLVM.so.20.1 138MB）
- 结果：`GL renderer: FD619` + `Using GL renderer` → Adreno 619 硬件加速生效
- 新问题：`failed to compile global XKB keymap` → weston 每 3 秒崩溃重启
  修复：解包 `xkb-data_2.41-2ubuntu1.1_all.deb`（388KB，/usr/share/X11/xkb）
- 产物：out/ubuntu-rootfs-2g-gpu3.img（libLLVM）、out/ubuntu-rootfs-2g-gpu4.img（+xkb-data）

### 蓝牙：uart1 起来了，但 UART 收到垃圾数据
- serial alias 修复后：`884000.serial: ttyHS1 MMIO:0x884000 (irq = 150) is a MSM` + `hci0: setting up wcn399x`
- 但 `Frame reassembly failed (-84)` + `QCA Version size mismatch len 15`（btqca.c:50 / hci_h4.c:121）
- 根因：sm6350.dtsi 的 `qup_uart1_rx`（gpio64）是 bias-disable，WCN3990 未驱动 TX 时浮空收噪声
  主线 msm8998 的 wcn3990 设备有同样注释和修复（RX 上拉 / CTS 下拉）
- 修复：patch_uart_bias_dts.py（&qup_uart1_rx bias-pull-up，&qup_uart1_cts bias-pull-down）
- 产物：out/boot-wifi5.img（待用户验证）

### modem 崩溃循环（WiFi 的最后障碍）
- `qcom_q6v5_pas: DOG detects stalled initialization` 每 ~65s 一次，recovering 后能重新 running
- IPCRTR 通道在 modem running 期间存在（`4080000.remoteproc:glink-edge.IPCRTR.-1.-1`）
- ath10k 已绑定（bind 报 EBUSY），但 QMI 无响应 → 无 wlan0
- 推测：sm6350 的 modem 依赖 adsp 提供的 QMI 服务；下一步准备启用 &adsp + adsp 固件（~15MB）

### 蓝牙打通（WCN3991，不是 3990）
- 修复 serial alias 后 uart1 → ttyHS1、hci0 创建，但仍报 `QCA Version size mismatch len 15`
- 关键推理：`edl_event_hdr`(2) + `qca_btsoc_version`(12) = 14 是 wcn3990 的期望；
  wcn3991 分支 `rlen += 1 = 15`，与收到的 15 完全吻合 → **芯片实际是 WCN3991**
- 改 DTS：`compatible = "qcom,wcn3991-bt"` → 版本读取立刻通过：
  Product ID 0x0a、SOC 0x40010320、ROM 0x0302、Patch 0xde9、controller 0x03200302
- 固件按版本要求为 `qca/crbtfw32.tlv` + `qca/crnv32.bin`（不是 fw21/crnv21）
- 最终日志：`QCA Downloading qca/crbtfw32.tlv` → `crnv32.bin` →
  `QCA FW build version: BTFM.CHE.3.2.0.c2-00044-QCACHROMZ-1` → `QCA setup on UART is completed`
- 用户空间：解包 bluez 5.72（+ libreadline8t64），启用 bluetooth.service（bluetoothctl 可用）
- 产物：out/boot-wifi8.img（42,692,608 B）、out/ubuntu-rootfs-2g-bt.img（2GB，含 bluez）

### 7.3.8 升级兼容性验证（完整构建通过）
- 下载 linux-7.3.8（清华 155MB），解压，跑完整 build-gauguin.sh 7.3.8 → 成功
- 差异核对：a6xx_catalog/sm7225.dtsi/geni_serial/ath10k snoc/q6v5_pas/btqca 完全一致；
  hci_qca 1 行上游修复；adreno_gpu 4 行（8xx GMEM）；dsi_phy_10nm 115 行全是我们自己的 PLL 补丁
- **唯一不兼容**：上游移除了 `DRM_PANEL_TIANMA_NT36672C`（7.3.7 有，7.3.8 无）
  → build 脚本改为"符号存在才启用 + 条件断言"
- 7.3.8 DTB 验证：gpu/wifi/mpss 均 okay，serial alias 与 uart rx 上拉都在
- 产物：out/boot-738-test.img（42,545,152 B，7.3.8 测试用，勿与 7.3.7 的 boot-wifi5 混用）


### 第二次刷机验证（boot-gpu-wifi3 + rootfs-2g-wifi）
- modem 手动 `echo start` 成功：`remoteproc0: remote processor modem is now up`（state=running）
- rpmsg 通道出现：`4080000.remoteproc:glink-edge.IPCRTR.-1.-1` 等 4 个
- ath10k bind 返回 EBUSY（已绑定、初始化中），仍无 wlan0
- **蓝牙根因**：`qcom_geni_serial 884000.serial: Invalid line -19`
  → 驱动用 `of_alias_get_id(node,"serial")` 取端口号，gauguin DTS 没有 serial alias
  → 修法：新增 `aliases { serial0=&uart9; serial1=&uart1; }`（patch_alias_dts.py）
- **modem 固件路径**：rproc 用 `rproc->firmware="modem.mdt"` → 实际请求 /lib/firmware/modem.mdt
  → 修法：`&mpss` 加 `firmware-name = "qcom/modem.mdt"`（patch_modem_dts.py 升级）
- **GPU**：`sync_state() pending due to 3d6a000.gmu`（GMU probe 未完成 → EGL 初始化失败）
  待用户提供 `dmesg | grep -i 3d6a000`
- 产物：out/boot-wifi4.img（42,610,688 B，含 alias + firmware-name）
        out/ubuntu-rootfs-2g-wifi2.img（modem-start 改为 start + 等 IPCRTR + 重试 ath10k）

## 2026-12-12 会话：ath10k 静默 + QRTR 服务确认

### 用户操作与结果
- 用户在设备上执行 dmesg -C → unbind/bind ath10k_snoc → dmesg 无任何输出 → ip link 无 wlan
- 检查用户粘贴日志发现：串口终端把每行开头吞掉（`echo 0.wifi > /sys/...` 到 shell 只剩 `<bus/platform/drivers/ath10k_snoc/unbind 2>/dev/null`），**unbind/bind 实际未执行**，所以 dmesg 为空不能作为证据

### 本轮源码核对（7.3.7）
- WiFi 节点在 sm6350.dtsi：`wifi@18800000`（qcom,wcn3990-wifi）→ 平台设备名应为 `18800000.wifi`，用户之前用的 `0.wifi` 可疑
- ath10k_snoc_probe 只做到 ath10k_qmi_init（日志均为 dbg 级）；真正上电在异步 core probe，失败会打 ath10k_err（"failed to send ... request" 等）
- WLFW QMI 服务：service 0x37（十进制 55）/ version 0x01，经 QRTR 查找
- net/qrtr 自带内核 ns（ns.c），qrtr-lookup 可直接使用
- 内核 QRTR 协议：NEW_LOOKUP=10、NEW_SERVER=4、QRTR_PORT_CTRL=0xfffffffe

### 环境检查（WSL rootfs）
- rootfs 已有 messagebus 用户、dbus.service/dbus.socket/bluetooth.service 及其 wants 符号链接，dbus-daemon 二进制在位 → 蓝牙 dbus 失败原因需在设备上看 journal
- rootfs 无 python3（无法用 ctypes 现场探测 QRTR）
- out/ubuntu-rootfs-2g-rmtfsP2.img 已生成并只读挂载验证：内含 /usr/bin/qrtr-lookup（23712B）与 /usr/bin/rmtfs（46432B）

### 下一步
1. 用户逐条（勿整段粘贴）执行：ls /sys/bus/platform/drivers/ath10k_snoc/ → 用真实设备名 unbind/bind → dmesg 抓 ath10k 报错
2. 刷 rmtfsP2 rootfs，跑 qrtr-lookup 确认 service 55（WLFW）是否存在
3. 同一轮抓 systemctl status dbus / journalctl -b -u dbus -u bluetooth，定位蓝牙 dbus 问题

#### 用户回报：设备名确认
- `ls /sys/bus/platform/drivers/ath10k_snoc/` → `18800000.wifi bind module uevent unbind`
- 结论：驱动已绑定，真实设备名为 `18800000.wifi`（此前 `0.wifi` 是错的）
- 下一步指令：开 ath10k debug_mask → dmesg -C → 正确设备名 unbind/bind → 抓 dmesg 看 probe 停在哪

#### 用户回报：正确设备名 unbind/bind（debug_mask=0xffffffff）
dmesg 全部输出：
```
[889.373388] ath10k_snoc 18800000.wifi: snoc remove
[889.376237] ath10k_snoc 18800000.wifi: snoc free resources
[889.424516] ath10k_snoc 18800000.wifi: snoc xo-cal-data return -22
[889.427465] ath10k_snoc 18800000.wifi: qmi msa.paddr: 0x8b500000, msa.vaddr: 0xcb820151
[889.429686] ath10k_snoc 18800000.wifi: snoc probe
```
之后无任何输出，ip link 无 wlan；bind 后设备重新出现在驱动目录。

#### 源码结论（关键突破）
- `ath10k_core_register()` 只在 `ath10k_snoc_fw_indication(ATH10K_QMI_EVENT_FW_READY_IND)` 中被调用（snoc.c:1389）
- 即：WLFW 的 FW_READY 不到达 → 固件下载/hif power_up 整条流程根本不启动，日志必然只有 "snoc probe"（dbg 级）
- 因此"静默"完全等于"QRTR 上没有 WLFW 服务 / 没有 FW_READY"，问题 100% 已定位到 QRTR 侧
- `snoc xo-cal-data return -22`：DT 缺 `qcom,xo-cal-data` 属性（-EINVAL，非致命，先记录）
- 内核 CONFIG_QRTR=y / CONFIG_QRTR_SMD=y；qrtr-lookup 静态链接 libqrtr（只依赖 libc.so.6）→ 镜像里可直接运行
- 终端显示的 `<` 截断只是显示问题，实际命令均已正确执行（unbind/bind/设备名都生效）

#### 待办
1. 不刷机先查：/proc/cmdline + debugfs regulator_summary 看 5 路 WiFi LDO 状态
2. 刷 rmtfsP2 → qrtr-lookup，确认 service 55（WLFW）及所有节点的服务列表
3. 抓 dbus/bluetooth journal

#### 用户回报：cmdline 与 regulator_summary
- cmdline 含 `regulator_ignore_unused`（ABL 留下的开关状态不会被内核清理，利于保留 WiFi 供电）
- 5 路 WiFi LDO 配置齐全：l2e=1304mV、l10e/l11e=3000mV、l4a=800mV、l7a=1800mV
- use/open 计数与 WiFi+BT 共用关系吻合（l2e/l7a/l10e open=2，l4a/l11e open=1）
- 注意：summary 电压列不等于已使能，需 `/sys/class/regulator/*/state` 确认
- 内核 qrtr ns 无 debugfs/proc 接口（只有 ns.c 内部工作队列）→ 必须刷 rmtfsP2 用 qrtr-lookup

#### 用户回报：regulator state + qrtr-lookup + dbus（rmtfsP2 镜像）
- 5 路 WiFi LDO 全部 `enabled`（供电正常）
- qrtr-lookup：只有 node 0（modem：IPA/thermal/时间/RMB/coex 等）与 node 5（adsp：SSC 400/SLIMbus/thermal 等）两套服务，**没有 service 55（0x37 WLFW）**，也没有第四方节点
- dpus：dbus.service 正常，bluetoothd 成功连上总线（`Bluetooth management interface 1.23 initialized`），仅 "Unknown group bluetooth" 警告（/etc/group 缺 bluetooth 组，无害）
- 内核 ns.c 验证：lookup 的 instance=0 是通配符（ns.c:318）→ 主线 ath10k 用 instance 0 也能匹配任意实例

#### 关键突破：modem 固件里的 wlan_pd 与 wlanmdsp.mbn
modem.b22 固件字符串：
```
msm/modem/wlan_pd
wlan_process
wlanmdsp.mbn
/readonly/firmware/image/wlanmdsp.mbn
/readonly/vendor/firmware_mnt/image/wlanmdsp.mbn
RFS_ENOENT - cannot find Wlan image, CANNOT spawn a PD
```
结论：**WLFW/QMI 服务宿主是 modem 固件里的 wlan_process 用户 PD，其镜像 wlanmdsp.mbn 由 modem 通过 RFS（rmtfs）从 firmware 分区读取**。我们的 rmtfs 分区表只映射了 modemst1/2/fsc/fsg → modem 拿不到镜像 → wlan PD 无法启动 → QRTR 无 WLFW → ath10k 永远等不到 FW_READY。

#### 修复动作
- 修改 rmtfs storage.c（已备份 storage.c.bak）：① 记录每个 open 请求路径；② 任何含 "firmware" 的路径统一映射到 `/dev/disk/by-partlabel/firmware`
- 交叉编译（`-DANDROID -Ishim -I qrtr-src/include` + qrtr 静态源码，strip 后 36592B），安装到 rootfs（旧版备份 rmtfs.bak2）
- 生成新镜像 out/ubuntu-rootfs-2g-rmtfsP3.img（从 rmtfsP2 复制后写入新 rmtfs，已挂载校验 hash 一致）

#### 下一步（用户）
1. 先看 `journalctl -b -u rmtfs` 是否已有 "request for unknown partition ... firmware" 记录（确认路径）
2. 刷 rmtfsP3 → 开机看 rmtfs 请求日志 → qrtr-lookup 应出现 service 55 → ath10k 开始固件下载

#### 用户回报（rmtfsP2 环境）
- `ls /dev/disk/by-partlabel/ | grep -i firmware` → 空：设备上没有名为 firmware 的分区标签
- rmtfs 日志只有 /boot/modem_fs1、/boot/modem_fs2 两条请求，**没有 firmware 请求**
- 重启 modem 后 qrtr-lookup 依旧无 service 55

#### 第三步突破：pd-mapper（servreg 服务定位器）
- 内核 `drivers/soc/qcom/qcom_pd_mapper.c`：按机器 compatible 匹配，`qcom,sm7225` → `sm6350_domains`
- `sm6350_domains[]` 含 `mpss_wlan_pd`：domain=`msm/modem/wlan_pd`、instance=180、services={kernel/elf_loader, wlan/fw}
- 即 modem 的 wlan PD 必须通过 servreg_loc（pd-mapper）应答服务 `wlan/fw` 的域信息才能启动；adsp 的 sensor PD 卡死很可能同因（adsp_sensor_pd 域）
- aux 设备由 remoteproc 驱动（qcom_q6v5_pas 等）在 DSP prepare 时通过 qcom_common.c 的 qcom_add_pdm_subdev 注册
- 当前 .config：QCOM_PD_MAPPER=m，但 rootfs 无模块目录 → 从未生效
- 已修改 build-gauguin.sh：`--enable QCOM_PD_MAPPER` + 断言 `CONFIG_QCOM_PD_MAPPER=y`（WSL 与工作区副本已同步，备份 build-gauguin.sh.bak-pdmapper）
- 正在后台重新编译 7.3.7 内核 + boot.img

#### 待确认
- 设备分区表全量标签（找 wlanmdsp.mbn 的真实位置，rmtfs 届时需要能服务它）

#### 构建完成：boot-wifi11-pdmapper
- build-gauguin.sh 7.3.7 重编成功（17:41），CONFIG_QCOM_PD_MAPPER=y、CONFIG_QCOM_PDR_MSG=y
- vmlinux 含 servreg 符号与 "PDM: found/returning domains" 字符串 → pd-mapper 已内建
- 产物：out/boot-wifi11-pdmapper.img（42,696,704 B）
- 本轮一起刷：boot-wifi11-pdmapper.img（boot）+ ubuntu-rootfs-2g-rmtfsP3.img（userdata）
- 验证点：dmesg 的 "PDM:" 日志、qrtr-lookup 新增 servreg 服务与 service 55（WLFW）、ath10k 开始固件下载、adsp sensor PD 是否不再 USER-PD DOG

#### 用户回报：完整分区表
- 无 `firmware` 分区；`vendor/system/odm/product` 都在 `super`（动态分区）里
- 物理分区含 modem / dsp / bluetooth / imagefv / msadp / core_nhlos 等

#### 本地找到 wlanmdsp.mbn，rmtfs 改为服务本地 FAT 镜像
- `dl/wcn3990/wlanmdsp.mbn` = Qualcomm DSP6 ELF（3,705,416 B）→ modem wlan_process PD 的镜像，现成可用
- 制作 `/home/yao14/gauguin/fw.img`：FAT16 16MB，内含 `image/wlanmdsp.mbn` 与 `firmware_mnt/image/wlanmdsp.mbn` 两种布局
- rmtfs storage.c 再改：`/readonly*` 或以 firmware 开头的请求 → 直接打开绝对路径 `/var/lib/rmtfs/firmware.img`（新增绝对路径支持），重编译并安装
- 新镜像 out/ubuntu-rootfs-2g-rmtfsP4.img（2GB，已验证 rmtfs hash 一致、firmware.img 16MB 在位）
- rootfs 中 `ath10k/WCN3990/hw1.0/firmware-5.bin` 仅 60B 属正常（WCN3990 的 API 文件，固件本体在芯片内部）

#### 下一次刷机组合
- boot：out/boot-wifi11-pdmapper.img（pd-mapper 内建）
- userdata：out/ubuntu-rootfs-2g-rmtfsP4.img（rmtfs 支持 firmware.img）
- 预期链路：PDM 日志 → rmtfs 收到 /readonly* 请求（wlan_pd 拉镜像）→ qrtr-lookup 出现 service 55 → ath10k 下载 board-2/firmware → wlan0

#### 用户回报：boot-wifi11 + rmtfsP4 启动验证
- qrtr-lookup 出现 **64 Service registry locator service**（node 1，pd-mapper 已在应答）
- **adsp `USER-PD DOG` 计数 = 0**：pd-mapper 顺带修好了 sensor PD 卡死
- 但 service 55（WLFW）仍无；rmtfs 仍只有 /boot/modem_fs1、modem_fs2 请求；ath10k 无日志
- dmesg 无 "PDM:"（驱动只用 pr_debug，正常）
- 下一步：dynamic debug 打开 qcom_pd_mapper.c，重启 modem 观察是否查询 servreg 及查询内容

#### 用户回报：modern 重启 + dynamic debug
- qcom_pd_mapper 无任何 PDM 查询日志 → modem 启动流程不查询 servreg
- 但 modem 重启后服务表大扩容（WDS/DMS/NAS/VOICE/UIM/IMS… 全部出现），说明 modem 完整初始化成功
- 修正：`QMI_SERVICE_ID_WLFW = 0x45 (69)`（kernel qmi.h:103），之前把 55 当 WLFW 是错的（55 = QMI-SLIM）；最新表中 69 仍不存在

#### 核心机制（ath10k 邮件列表 2023-12 + tqftpserv 源码确认）
- **wlanmdsp.mbn 由 modem DSP 通过 QMI TFTP（tqftpserv，QRTR service 4096/version 1）请求**，虚拟路径 `/readonly/firmware/image/wlanmdsp.mbn`
- tqftpserv 按 remoteproc 固件目录翻译：`firmware-name = "qcom/modem.mdt"` → 搜索 `/lib/firmware/updates/qcom/` → `/lib/firmware/qcom/wlanmdsp.mbn`
- 这就是 rmtfs 从来收不到固件请求的原因：传输层不是 RFS，而是 TFTP
- 参考：ath10k 邮件列表确认需要三件套 ath10k/WCN3990/hw1.0/{firmware-5.bin,board-2.bin} + qcom/<soc>/wlanmdsp.mbn

#### 构建与集成 tqftpserv
- 源码：linux-msm/tqftpserv master（dl/tqftpserv-src），xz/zstd 头文件自带 stub，无需额外库
- 编译：tqftpserv-aarch64（34,896 B，仅依赖 libc）
- rootfs 新增：/usr/bin/tqftpserv、/lib/firmware/qcom/wlanmdsp.mbn（3.7MB）、tqftpserv.service（Before=modem-start，multi-user.target.wants 已链接）
- modem-start.service 的 After 增加 tqftpserv.service
- 新镜像：out/ubuntu-rootfs-2g-wlfw1.img（2GB，已挂载验证文件/链接/顺序）
- boot 不变：boot-wifi11-pdmapper.img

#### 用户回报：tqftpserv bad-setting
- `systemctl status tqftpserv` → Loaded: bad-setting（unit 解析/ExecStart 校验失败），服务从未启动，journal 无条目
- qrtr 中仍只有 64（servreg locator），无 69（WLFW）
- 本地 hexdump 校验：unit 文件 LF、无 BOM、语法经 systemd-analyze verify 通过（WSL systemd 249）
- 怀疑点：设备上 /usr/bin/tqftpserv 缺失/不可执行（systemd v255 对 ExecStart 校验会报 bad-setting）
- 处理：设备端确认文件 + systemd-analyze verify；同时手动启动 tqftpserv 做功能验证（绕过 systemd）

#### 用户回报：wlfw1 镜像内容损坏
- `/usr/bin/tqftpserv` 存在但执行报 `Exec format error`；`systemctl cat` 显示 unit 为空；verify 报 "no ExecStart"
- 结论：wlfw1 镜像中 tqftpserv 相关文件内容是坏的（块被清零）——原因是在 DrvFs（/mnt/c）上的镜像文件做 loop rw 写入，数据未真正持久化
- 修复：改用 `mkfs.ext4 -F -d root` 从 rootfs 目录直接重建镜像（全程 WSL 原生文件系统），产物 out/ubuntu-rootfs-2g-wlfw2.img
- 校验：tqftpserv sha256 与源一致（3708d17…）、unit 248B、ELF 魔数正确、rmtfs 为最新（50da9f6…）、镜像 WSL 侧与 out/ 侧 sha256 完全一致（bb15156…）
- 注意：rmtfs 镜像仍是块拷贝（写入 DrvFs loop），若后续再改文件也改用 mkfs.ext4 -d 重建

#### 用户回报：wlfw2 启动，WLFW 已上线！
- tqftpserv active（PID 378），日志出现 modem 的 TFTP 请求：wlanmdsp.otaupdate / ota_firewall/ruleset / modem_pr/so/626_0_0.mbn（均缺失但属于可选）
- **qrtr 出现 `69 1 0 0 89 ATH10k WLAN firmware service`** → wlan PD 成功启动
- **ath10k QMI 握手成功**：`chip_id 0x320 chip_family 0x4001 board_id 0xff soc_id 0x400d0000`、`fw_version 0x33178013`、`WLAN.HL.3.3.1.c11-00019-QCAHLSWMTPLZ-1`
- 但 wlan0 尚未出现，dmesg 无后续 ath10k 日志
- 已核对 board-2.bin：含 `bus=snoc,qmi-board-id=ff,qmi-chip-id=320,variant=GO_HOMESTAR`（匹配 chip_id 0x320），板型数据可用
- 下一步：等待/观察 + 打开 debug_mask 重新绑定时序定位卡点

#### 用户回报（上传完整日志）：固件启动成功！
- boot 时 13.27s：target info + htt-ver 3.85，13.387s 随机 MAC → wlan0 已注册
- rebind 详细日志：firmware api 5 / non-bmi，HTC Control/HTT/WMI 全部 ready，`firmware 1.0.0.881 booted`，WMI svc/event ready，htt 3.85，wmi pdev suspend → `boot suspend complete`
- 随后 `boot hif stop` / `boot hif power down` / `qmi wlan mode req completed: 4` / `soc power off` → 源码确认这是 `ath10k_core_probe_fw` 末尾的正常流程（probe 只读能力，接口 up 时再启动）
- wlan0 存在但 state DOWN

#### 无线工具准备
- 下载 arm64 deb：iw 6.7-1build1、wpasupplicant 2.10-21ubuntu0.4、libnl 3.7.0-0.3build1.1 三件套、libpcsclite1 2.0.3-1build1
- dpkg-deb -x 解包到 rootfs，依赖核对：libnl-3/genl/route、libdbus、libssl/libcrypto 均在，补上 libpcsclite.so.1
- 新镜像 out/ubuntu-rootfs-2g-wlfw3.img（mkfs.ext4 -d 重建，sha256 5b19e46…，WSL/out 双侧一致）；已含 wpa_supplicant/iw/wpa_passphrase/wpa_cli
- 下一步：当前系统直接 `ip link set wlan0 up` 验证；刷 wlfw3 后 iw 扫描 + wpa_supplicant 连接 + networkd DHCP

#### 用户回报：wlan0 up + iw 测试
- `ip link set wlan0 up` 成功：`<NO-CARRIER,BROADCAST,MULTICAST,UP> state DOWN`（未关联前正常）
- dmesg 显示固件正常重启并收到大量 WMI（set sta ps、uapsd、psmode、monitor recalc）→ 驱动/固件通信正常
- `iw dev wlan0 scan` 报 `command failed: Network is down (-100)`
- 发现不一致：`iw dev` 显示 ifindex 4 / MAC 22:64…，`ip link` 显示 index 5 / MAC 46:e4… → 之前 unbind/bind + 多次 probe 残留导致接口状态混乱
- 计划：刷 wlfw3 后干净重启，单次 probe 下复测 scan；同时检查 rfkill soft/hard 状态

#### WiFi 完全打通 ✓（干净重启后）
- rfkill soft/hard 全 0；wlan0 `ip link set up` 正常
- `iw dev wlan0 scan` 成功扫到 AP（含 Country CN、HT 能力）
- wpa_supplicant 关联 `ChinaNet-Yao`（5GHz，5200MHz，-67dBm）
- networkd DHCP 成功：wlan0 拿到 192.168.0.55/24，state UP,LOWER_UP
- 仅缺 ping 工具（iputils-ping 未装），不影响联网
- **WiFi 阶段完成**：modem wlan_pd（pd-mapper+rmtfs）→ tqftpserv 供 wlanmdsp.mbn → QMI WLFW(69) → ath10k 固件 WLAN.HL.3.3.1 → wlan0 工作
- 下一步：蓝牙确认（bluetoothctl show / scan）+ Phosh 手机界面

#### apt 可用；蓝牙 bluetoothd 看不到控制器
- `apt-get update` 成功（仅 sources.list 与 ubuntu.sources 重复的 W 警告）
- 内核 BT 正常：QCA 固件下载完（BTFM.CHE.3.2.0.c2）、`QCA setup on UART is completed`、/sys/class/bluetooth/hci0 存在
- 但 `bluetoothctl list` 为空、`show` 报 No default controller available；restart bluetooth 无效
- rootfs 根目录 1.3G（2G 镜像剩 ~0.7G）；main.conf `AutoEnable=true`；btmgmt/hciconfig 已在镜像内
- 下一步：`hciconfig -a`、`btmgmt info`、debugfs 判定是内核 unconfigured 状态还是 bluetoothd 侧问题
- Phosh 计划：需扩容到 4G 镜像后在线 apt 安装（网络已通）

#### 蓝牙诊断：hci0 存在但 DOWN RAW，mgmt 无索引
- `hciconfig -a`：hci0 Type Primary Bus UART，BD Address 39:98:00:00:5A:AD，**DOWN RAW**，ACL/SCO MTU 0:0
- `btmgmt info`：**Index list with 0 items**；`bluetoothctl list` 空
- dmesg：QCA 固件下载完成、`QCA setup on UART is completed`，之后无更多 hci0 消息
- 推断：hci_qca setup 成功后，hci_dev_do_open 的后续（reset/read buffer size 等）未完成 → 内核未向 mgmt 注册索引 → bluetoothd 看不到控制器
- 下一步：`hciconfig hci0 up` 抓具体错误（怀疑 UART 高速 3.2Mbps 切换问题）

#### 蓝牙根因定位：HCI_UNCONFIGURED（BD 地址未烧录）
- `hciconfig hci0 up` → `Can't init device hci0: Operation not supported (95)` = -EOPNOTSUPP
- 内核 hci_core.c：HCI_UNCONFIGURED 时所有 open/reset/inquiry 均返回 -EOPNOTSUPP，mgmt 也不注册索引（btmgmt Index list 0 → bluetoothctl 看不到）
- 来源：btqca.c `qca_check_bdaddr()`：控制器 BD 地址 == NVM(crnv32.bin) 内嵌地址时判定"地址未烧录"，设 HCI_QUIRK_USE_BDADDR_PROPERTY → hci_sync 置 HCI_UNCONFIGURED
- hciconfig 显示 `39:98:00:00:5A:AD`（首字节带多播位，非法）= NVM 占位地址，实锤
- 修复：bluetooth 节点加 `local-bd-address = [02 00 00 5a ad 01]`（本地管理地址）→ public_addr 非零，qca_check_bdaddr 提前返回，不再置 UNCONFIGURED
- patch_wifi_bt_dts.py 升级为幂等补属性（备份 .bak-bdaddr），当前 DTS 已打补丁
- 后台重编 boot（boot-wifi12-btaddr.img）
- 4GB 镜像 out/ubuntu-rootfs-4g-wlfw4.img 已构建校验（3.9G 容量，已用 1.2G，余 2.5G），供 Phosh 安装

#### 构建完成：boot-wifi12-btaddr
- 18:21 编译完成；DTB 中已包含 `local-bd-address` 属性
- out/boot-wifi12-btaddr.img（42,696,704 B，sha256 42a34ba… 与 ~/gauguin/out/boot.img 一致）
- 下一次刷机：boot-wifi12-btaddr.img + ubuntu-rootfs-4g-wlfw4.img（4G 供 Phosh）
- 验证点：btmgmt info 出现 1 个索引、bluetoothctl show 显示 Controller 02:00:00:5A:AD:01、scan 可扫到设备

#### wlfw4 启动失败根因：4GB 镜像刷写不完整
- 串口日志：`sb@0x438: 53 ef 01 00`（ext4 魔数在），但 `JBD2: no valid journal superblock found` / `EXT4-fs (sda35): Could not load journal inode` → mount rc=255 → 停在 initramfs shell
- 本地校验：wlfw4 / wlfw3 的 `e2fsck -fn` 均 clean、journal inode 8 正常 → 源镜像无问题，是 4GB 刷写中途不完整
- 设备当前实际运行 boot-wifi11（kernel #59，17:41），boot-wifi12 未刷上
- 恢复方案：刷 wlfw3（2G，已验证）+ boot-wifi12；进系统后 `resize2fs /dev/disk/by-partlabel/userdata` 在线扩容（userdata 118GB），替代大镜像
- 已向用户提供 fastboot 刷写命令（boot-wifi12-btaddr.img + ubuntu-rootfs-2g-wlfw3.img）

#### 刷回成功：扩容 + 蓝牙修复生效
- `resize2fs /dev/disk/by-partlabel/userdata` 在线扩容成功：/dev/sda35 → 106G（可用 100G）
- WiFi 重连：wlan0 UP/LOWER_UP，仅拿到 IPv6 link-local，IPv4（DHCP）待确认
- **蓝牙完全正常**：`btmgmt info` Index list 1 item；hci0 powered，支持 BR/EDR+LE；`bluetoothctl show` 显示 Controller `01:AD:5A:00:00:02`（public，DT 字节序反转的正常结果）、Powered yes、Name gauguin
- 蓝牙阶段完成；下一步装 Phosh（noble 包内含 /usr/lib/systemd/system/phosh.service、phosh-session、wayland-sessions/phosh.desktop）

#### Phosh 安装准备
- apt 首次失败原因：① 设备时钟停在 10 月，导致 noble-updates/security/backports 的 InRelease "not valid yet"（差 57 天）；② Ubuntu noble 没有 squeekboard 包
- 用户已执行 `date -s` 校时后 apt-get update，E: 错误消失，仅剩 sources.list 与 ubuntu.sources 重复的 W 警告
- 下一步：清理重复源 → 安装 phosh phoc → 查 squeekboard 替代（stevia/wvkbd）→ 配置自启

#### Phosh 安装受阻：两个依赖问题
- `libncursesw6 : Depends: libtinfo6 (= 6.4+20240113-1ubuntu2)` 版本锁死（此前手工解包 deb 导致版本错配）
- `mesa-libgallium : Depends: libllvm20`（GPU 阶段是手工拷贝 .so，dpkg 里没有 libllvm20 包）
- `squeekboard` 在 noble 不可用；**`phosh-osk-stub` 可用**（作为屏幕键盘）
- 处理顺序：装 libllvm20 + libncursesw6 → `apt --fix-broken install` → 装 phosh phoc phosh-osk-stub

#### Phosh 0.38.0 安装成功
- phosh / phoc / phosh-osk-stub 均为 0.38.0-1（noble/universe）
- phosh.service 关键参数：`User=1000`、`PAMName=login`、`TTYPath=/dev/tty7`、`ExecStart=capsh --noamb -- -c "exec /usr/bin/phosh-session"`、`WantedBy=graphical.target`
- 启动前提：UID 1000 用户存在、capsh（libcap2-bin）、seatd 可访问、logind/dbus 正常
- 下一步：建用户与组 → 手动 `systemctl start phosh.service` 验证 → 成功后 enable + set-default graphical.target

#### Phosh 启动准备（现状）
- 无 UID 1000 用户；组：audio(29)/video(44)/input(997)/render(994) 存在，**无 seat 组**
- capsh 在 /usr/sbin/capsh；/dev/dri/card1(video)、renderD128(render) 正常
- 方案：useradd -u 1000 gauguin + video/render/input/audio + 新建 seat 组并加入；restart seatd；手动 start phosh.service 验证

#### Phosh 首次启动：phoc 已运行，屏幕未切换
- gauguin(1000) 建好，组齐全（audio/video/input/render/seat）；seatd 重启成功
- `systemctl start phosh.service` → active (running)，Main PID 7749 为 phoc（gnome-session --session=phosh）
- PAM 缺 pam_lastlog 的警告（无害）
- 屏幕仍显示原桌面 → 怀疑 weston.service 仍占用 DRM/显示，或当前 VT 不在 tty7
- 下一步：查/停 weston → chvt 7 → 复查 phosh 状态与 journal

#### Phosh 成功进入图形界面！
- 停用 weston + chvt 7 后屏幕进入 Phosh（用户确认「进去了」）
- gauguin(1000) 是 useradd 建的，密码默认锁定 → 需 `passwd gauguin` 或 `printf 'gauguin:xxx\n' | chpasswd` 设置后解锁
- 后续：enable phosh.service + set-default graphical.target 开机自启；验证触摸/方向/缩放
- 三个阶段目标全部达成：GPU ✓ WiFi ✓ 蓝牙 ✓ Phosh ✓

#### Phosh 桌面可用：触摸/显示正常；控制中心开关失效 + 移动数据问题
- Phosh 正常进入，**触摸与显示都正常**
- 控制中心多数开关无效：WiFi 开关依赖 NetworkManager（当前用 networkd + 手动 wpa_supplicant）；亮度依赖 backlight 设备；蓝牙/rfkill 理论上可用
- 移动数据/通话：modem 固件可运行（QDRT 里 WDS/DMS/NAS/VOICE/UIM 服务齐全），但 mainline 缺数据面（IPA/rmnet 或 BAM-DMUX）+ ModemManager 适配 + 通话音频链路 → 暂不可用，属独立专项
- 方案：装 NetworkManager 接管 WiFi；检查 /sys/class/backlight 与 power_supply；后续再评估移动网络投入

#### 用户反馈（附屏摄）：WiFi 开关无效、电源菜单要 root 密码、电池 0%
- 截图1：关机对话框要求认证 "root" 密码（原因：root 串口会话在线 → logind poweroff 多为多会话 → 需 polkit 授权）
- 截图2：控制中心正常显示亮度/音量滑条、WiFi 关闭带斜杠、Cellular/蓝牙项、电池 0%（power_supply 为空）
- 现状：/sys/class/backlight/backlight 存在（亮度可调）；power_supply 空（无电池/充电器驱动）；时间回到 Oct 15（无 RTC/NTP）
- 方案：装 NetworkManager（WiFi 开关）→ polkit 规则免密关机/重启 → systemd-timesyncd 对时；电池与蜂窝后续专项

#### NM 接管后的遗留问题（用户日志 note9proLinux09.txt）
- NM 1.46.0 已安装并启用，systemd-networkd 已停，`nmcli` 中 wlan0 已被 NM 管理（disconnected）
- polkit 规则已写入 /etc/polkit-1/rules.d/49-gauguin-power.rules 并重启 polkit，但关机仍提示 root 认证
- 用户反馈：① WiFi 仍连不上 ② 关机/重启仍要密码 ③ 息屏后唤醒只有背光 ④ 控制中心蓝牙开关需修
- 疑点：WiFi 可能是 wpa_supplicant.service 未启用（NM 需要它做 supplicant）；唤醒问题疑与 DSI panel unblank 有关
- 下一步：查 wpa_supplicant/bluetooth 服务、polkit 加载日志、/sys/power/state 与唤醒时 dmesg

#### WiFi 控制中心开关验证通过：nmcli 可扫描
- 用户执行 `systemctl status wpa_supplicant` → active (running)，`systemctl enable --now wpa_supplicant`、`nmcli radio wifi on` 均无报错
- `nmcli device wifi list` 成功列出 AP：DIRECT-6B-HP Smart Tank 580-590、ChinaNet-Yao（2.4G ch11/ch40 与 5G 隐藏 SSID 76:39:89:5B:C0:05）、LuFu20-104 2.4G 等
- 结论：NetworkManager + wpa_supplicant 链路正常，WiFi 开关/扫描已修好
- 下一步：`nmcli device wifi connect "ChinaNet-Yao" password ...` 验证关联+DHCP；并行收集 polkit 关机认证 / 息屏唤醒 / 蓝牙开关诊断

#### 关机认证根因：polkit 规则文件是空的
- `loginctl list-sessions`：c1 gauguin seat0 tty7（Phosh）、c2 root ttyGS0（串口 getty）→ 关机被判定 multiple-sessions
- `ls -l /etc/polkit-1/rules.d/`：**49-gauguin-power.rules 大小为 0**（之前写入失败），polkit 实际只加载了 6 条规则
- polkit 日志实锤：`Operator of unix-session:c1 FAILED to authenticate ... org.freedesktop.login1.reboot-multiple-sessions`
- `CanPowerOff` 返回 `s "challenge"` → polkit 未放行
- 修复：用 heredoc 重写规则（限定 power-off/reboot/suspend/hibernate 及其 -multiple-sessions/-ignore-inhibit 变体），restart polkit 后 CanPowerOff 应返回 yes

#### 用户回报：蓝牙/自启/休眠状态
- `rfkill` 命令未安装（`rfkill: command not found`）→ 需 `apt-get install -y rfkill` 才能做诊断
- bluetooth.service active (running)（bluetoothd PID 370），`bluetoothctl show` 正常：Controller 01:AD:5A:00:00:02、Name gauguin、Class 0x0000020c
- phosh journal 无 blue/rfkill 相关条目（既无错误也无动作）
- `systemctl is-enabled phosh.service` = enabled，`get-default` = graphical.target → 开机直达 Phosh 已确认
- `/sys/power/state` = `freeze mem` → 内核支持 s2idle 与 deep；息屏问题需先区分 phoc DPMS 熄灭 vs 真正 suspend/resume 失败
- 设备时钟仍停在 Oct 15（比实际 12-12 慢近两个月），WiFi 未连通前 timesyncd 无法对时

#### rfkill 安装完成：蓝牙/无线均未被软硬阻塞
- `apt-get install -y rfkill` 成功（rfkill 2.39.3-9ubuntu6.7）
- `rfkill list`：0 hci0 Bluetooth soft/hard blocked no；1 phy0 Wireless LAN soft/hard blocked no
- `bluetoothctl show`：Powered yes、Discovering no
- 结论：BlueZ + rfkill 状态全部正常，剩下只需确认 phosh 控制中心开关是否真的发出 org.bluez 属性请求
- 下一步：点开关同时用 dbus-monitor 抓 /org/bluez/hci0 消息；并继续等 WiFi 连接、CanPowerOff、息屏唤醒日志

#### 用户回报：点蓝牙开关后 Powered 仍为 yes（无反应）
- 连续两次 `bluetoothctl show | grep Powered` 都是 yes → 开关点击完全没传递到 BlueZ

#### 根因定位（phosh 0.38 源码分析，经代理下载官方 tarball）
- `src/bt-manager.c`：蓝牙开关并不直接调 BlueZ，而是通过 **session bus 的 `org.gnome.SettingsDaemon.Rfkill`（gsd-rfkill）** 读写 `BluetoothAirplaneMode`；若该服务不存在 → proxy 创建失败 → `present=FALSE` → `set_enabled()` 里 `if (!self->present) return;` 直接返回（点开关毫无动作）
- `src/settings/brightness.c`：亮度滑条走 `org.gnome.SettingsDaemon.Power.Screen.Brightness`（gsd-power）→ 没装 gsd 时亮度也不可用
- `src/wifi-manager.c`：WiFi 开关直接走 libnm（NM）→ 装 NM 后可用
- phosh 的 debian/control 里 `gnome-settings-daemon` 只是 **Recommends**，未装则既无 gsd-rfkill 也无 gsd-power → 与"控制中心那些全都没用"完全吻合
- 处理：`apt-get install -y gnome-settings-daemon`，然后重启 phosh（bt manager 在启动时建 proxy，失败后不会自动重试）

#### 用户确认 gsd 已安装并重启 phosh
- `dpkg -l`：gnome-settings-daemon 46.0-1ubuntu1.24.04.1 与 -common 均已是 ii（不是缺失）
- `apt-get install` 提示已是最新；`systemctl restart phosh.service` 已执行
- `chvt` 命令不存在（rootfs 未装 kbd）→ 不影响，phosh 会话本就在 tty7
- 待验证：重启后蓝牙开关是否生效、亮度滑条是否生效；若仍无效需查 gsd-rfkill 是否在 gauguin 会话总线上注册（/dev/rfkill ACL、D-Bus activation）

#### 根因二：gsd-rfkill 打不开 /dev/rfkill（uaccess ACL 未授予）
- 用户回报：点蓝牙/拉亮度都没反应；gsd-rfkill、gsd-power 进程都在（PID 2384/2379），D-Bus 会话总线上 `org.gnome.SettingsDaemon.Rfkill` / `.Power` 均已注册
- journal 关键错误：`gsd-rfkill[2384]: Could not open rfkill device: Could not open RFKILL control device, please verify your installation`（每次重启 phosh 都复现）
- `/dev/rfkill` 权限为 `crw-rw-r-- root root`，**没有 ACL（无 + 号）**
- 原因：/dev/rfkill 是 root:root 0644，普通用户只能靠 logind 的 uaccess ACL；而 `loginctl list-sessions` 显示 c1(gauguin, seat0, tty7) 状态是 **online 而非 active**（active 的是无 seat 的 root ttyGS0 串口会话），非 active 会话拿不到 uaccess ACL
- 亮度同理：gsd-power 通过 logind 写亮度，也依赖会话 active
- 处理方向：`chvt 7` 让 tty7 成为活动 VT（装 kbd）→ c1 变 active → udev uaccess 规则给 /dev/rfkill 加 `user:gauguin:rw-` ACL → 重启 phosh 重建 bt proxy；持久化用 phosh.service drop-in `ExecStartPost=/usr/bin/chvt 7`
- 若 ACL 仍不生效，兜底：udev 规则把 /dev/rfkill 组改为 gauguin 所在的 input 组（0660）

#### 用户回报（屏摄）：phosh 重启后屏幕变成内核日志，adsp 崩溃刷屏
- 用户执行第 2 步（restart phosh + chvt 7）后，屏幕显示的是 fbcon 内核日志而非 Phosh → phoc 没在跑或已退出
- 日志内容：
  - `rfkill1: input handler disabled`
  - 大量 `remoteproc remoteproc0: crash detected in adsp: type fatal error`、`PDR service sensor_process crash`、`adsp: type fatal error`、`TMR_CLNT 0x1:0xe5:dog_virtual_user`，从 [1339s] 到 [1422s] 反复崩溃
  - `remoteproc0: remote processor adsp is now up` 反复重启
- 判断：adsp/sensor_process PD 进入崩溃-重启循环（可能与 phosh/gsd 启动后访问传感器或已有缺陷有关），同时 phosh 未起来
- 下一步：先 `echo 1 > /proc/sys/kernel/printk` 停刷屏 → 查 phosh 状态与 journal → 重启 phosh；再确认 /dev/rfkill ACL 与 adsp 崩溃计数

#### 进展：亮度可调、蓝牙/WiFi 可开关；但设备/网络连接管理仍不可用
- 用户回报：亮度正常调节，蓝牙与 WiFi 开关均生效 → gsd + 会话 active 路线成功
- 遗留：无法连接/断开蓝牙设备或 WiFi 网络
- 源码分析（phosh 0.38）：
  - 蓝牙长按 → `open_settings_panel("bluetooth")` → D-Bus 激活 `org.gnome.Settings`（gnome-control-center）→ 未安装则无任何界面；phosh 自身只有开关，没有设备列表
  - WiFi 有内建状态页（`PhoshWifiStatusPage`），点网络 → `nm_client_add_and_activate_connection_async(NULL, dev, ap)`；WPA 密码由 phosh 注册的 NM secret agent（`network-auth-manager.c`）弹窗索取
  - wifi-manager.c 只负责 radio on/off，不提供"断开某个网络"的入口（只能关 WiFi 开关或用 nmcli）
- phosh debian/control 的 Recommends 不含 gnome-control-center → 蓝牙管理界面天然缺失
- 下一步：CLI 验证 NM 能否连接（排除 UI 问题）→ 抓 NM/phosh 日志；蓝牙先 bluetoothctl 配对，再决定装 gnome-control-center 还是 blueman

#### 用户决策：蓝牙管理界面采用 gnome-control-center
- 方案对比（gnome-control-center / blueman / 纯 bluetoothctl）后用户选择 gnome-control-center
- 理由：phosh 长按蓝牙图标本来就是通过 D-Bus 激活 org.gnome.Settings，装完即可原生集成
- 待执行：`apt-get install -y gnome-control-center`，长按蓝牙图标验证是否打开蓝牙面板
- WiFi 侧仍等 nmcli 连接测试结果与 NM/phosh 日志

#### 用户重启后：亮度与蓝牙开关再次失效；息屏唤醒仍只亮背光
- 符合预期：第 3 步（chvt 持久化）没做，重启后 tty7 不是活动 VT → c1 回到 online → logind 不再给 /dev/rfkill 发 uaccess ACL → gsd-rfkill 又打不开；亮度（logind SetBrightness）同样需要 active 会话
- 修正做法：phosh.service drop-in 必须用 **ExecStartPre**（phosh 的 ExecStart 是 phosh-session 主进程，ExecStartPost 要等会话结束才执行，不能用）
- 另加兜底 udev 规则：/dev/rfkill 0600/0640 → 0660 root:input（gauguin 在 input 组），使蓝牙开关不依赖会话 active
- 息屏唤醒问题待重启后复现并抓 `journalctl -b | grep -iE "suspend|resume|PM:"`；gsd-power 现在在跑，可能把电源键变成真 suspend，需要区分

#### 用户新需求：设置 root 密码 + 恢复关机/重启认证 + 关机重启点了没反应
- 需求拆解：① 给 rootfs 的 root 设密码（gnome-control-center 等 polkit 弹窗要用）② 设完密码后把"关机/重启需认证"恢复 ③ 当前关机和重启"用不了"需排查
- 方案：
  - `passwd root`（提醒：设完后串口 getty 登录 root 也必须输密码，务必记住）
  - 备用 `passwd gauguin`（gauguin 由 useradd 创建、密码默认锁定）
  - 把 49-gauguin-power.rules 改名 .disabled 并 restart polkit → 恢复 auth_admin 行为
  - 用 `CanPowerOff` 看返回值；用 `systemctl poweroff` 验证 CLI 能否关机，区分 polkit 问题 vs 关机流程本身卡住
- 待用户回传：点击关机/重启后的现象（弹框/卡住/无反应）、polkit 日志、CanPowerOff 返回

#### 用户确认：`systemctl poweroff` 也无法关机（系统级卡住）
- 说明不是 polkit/菜单问题，而是关机流程本身走不完
- 内核侧核查：sm6350.dtsi L507 有 `psci { compatible="arm,psci-1.0"; method="smc"; }`，CPU 均 enable-method="psci" → PSCI 节点存在，理论上支持 SYSTEM_OFF/SYSTEM_RESET
- 需要区分三种情况：
  1. userspace 停止阶段卡在某个 unit（systemd 打印 "A stop job is running for ..."）
  2. 已到 "Reached target System Power Off" 后内核/ABL 断电失败
  3. adsp 崩溃循环导致 remoteproc 停止卡死（remoteproc0 一直在 crash/restart）
- 诊断步骤：`sync; reboot -f`（内核级重启）→ 能重启则 PSCI 正常、问题在 userspace；否则改内核电源路径
- 另测：`systemctl poweroff & sleep 10; systemctl list-jobs` 看挂起作业；journal 是否持久化（/var/log/journal）决定能否用 `journalctl -b -1`

#### 用户回报：reboot -f 正常（偏慢）；关机仍不要密码；转查息屏
- `reboot -f` 能正常重启（只是慢）→ 内核 PSCI SYSTEM_RESET 正常，关机卡顿/慢在 userspace 停止流程
- 关机仍免密：说明 49-gauguin-power.rules 仍是启用状态（或 polkit 的 auth_admin_keep 5 分钟缓存），要恢复认证需禁用规则 + restart polkit
- 用户决定先排查息屏唤醒（只亮背光）
- 面板驱动分析：panel-csot-nt36672c.c 只实现 prepare/unprepare（无 enable/disable）；unprepare 里发 0x28+0x10 并下电+复位，prepare 重新上电+reset+全量初始化+PPS → DPMS 关屏/开屏会完整重初始化面板
- 重点怀疑：开屏时 DSI PHY PLL 重新锁频失败（此前就有 lock failed/Zero divisor 历史），或面板 init 命令在 host 未就绪时发送失败
- 下一步：复现息屏→唤醒后抓 dmesg（pll/dsi 报错）、journal suspend/resume、backlight 值、phosh 日志

#### 用户回传 dmesg（开机 88s，未含息屏复现）
- 系统刚启动，dmesg 末尾仅到 88s；无任何 `DSI PLL`/`lock failed`/`Zero divisor` 报错
- 无 suspend/resume 记录（`journalctl | grep -iE "suspend|resume|PM:"` 只有 genpd 一行）→ 之前的息屏是 DPMS 关屏，不是 suspend
- backlight brightness / actual_brightness = 4095 / 4095（当前满亮）
- phosh.service 启动日志显示 ExecStartPre 的 chvt 以 PAM login 会话运行（`(chvt)[654]`），说明 VT7 drop-in 已生效
- 触摸驱动 `novatek-nt36672c-spi` 正常，报告计数持续增长（reports/touches）
- 关键：需要用户在"只亮背光"状态下抓到当时的 dmesg/journal，并确认触摸是否仍在上报（判断系统是否活着、只是显示链路挂了）
- 另观察到 adsp sensor_process 仍周期性崩溃（47s、87s 各一次），记为遗留问题

#### 用户上传完整 dmesg/journal：确认息屏是 phosh DPMS，且内核零报错
- dmesg 全程无 `DSI PLL`/`lock failed`/`Zero divisor`/`dsi`/`panel` 报错
- journal 关键行：`systemd-logind: Power key pressed short.` ×4（12:27:52、12:27:53、12:28:45、12:28:47）→ 电源键由 logind 看到，但 phosh 持有 handle-power-key inhibitor，由 phosh 的 screen-saver-manager 处理
- phosh 源码确认：`screen-saver-manager.c` 里 `on_power_button_pressed` → `screen_saver_set_active` → `phosh_shell_enable_power_save()`（phoc DPMS）；L764 申请 `handle-power-key` inhibitor，L861 绑定 `XF86PowerOff`
- 无 suspend 记录 → 不是 suspend/resume；面板驱动 prepare/unprepare 实现完整（on 里有 0x11+0x29，off 里有 0x28+0x10）
- 推断：问题在 phoc/wlroots 的 DPMS off/on 恢复路径（可能 unblank 未真正重新提交模式或面板未重新初始化）
- 下一步：用 wlr-randr 手动 DPMS off/on 做隔离测试；开 phosh debug 日志；确认息屏时是否全黑

#### 用户执行：wlr-randr 连不上（socket 是 wayland-0）；phoc 报一次 Atomic commit EBUSY
- `/sys/class/drm/`：card1、card1-DSI-1、card1-Writeback-1、renderD128（无 card0）
- Wayland socket 实际是 `/run/user/1000/wayland-0`，之前用 wayland-1 导致 "failed to connect to display"
- phoc 日志（12:26:31）：`[backend/drm/atomic.c:73] connector DSI-1: Atomic commit failed: Device or resource busy`
- 用户描述息屏/唤醒后为"灰色的微光"（背光在、无图像）
- 下一步：改用 WAYLAND_DISPLAY=wayland-0 重试 wlr-randr；在灰光状态读 card1-DSI-1/dpms、status、brightness，并用 debugfs dri state 判断 CRTC 是否真的 active；同时关注 EBUSY 是否在唤醒时复现

#### 用户执行 wlr-randr（wayland-0）：输出处于 Enabled: no
- `wlr-randr` 初始输出：DSI-1 / 1080x2400@120Hz / **Enabled: no**（此时屏幕是灰光状态）
- `--off` 与 `--on` 均无报错返回
- 内核侧：card1-DSI-1/dpms=On、status=connected；backlight brightness/actual=1257（gsd 恢复为较低亮度）
- dmesg 仍只有 adsp 崩溃循环（已 #16 次），无 DSI 报错
- phoc 0.38 源码分析（src/output.c:1624 `phoc_output_handle_output_power_manager_set_mode`）：
  - 读取 `current = self->wlr_output->enabled`，若 `enable == current` 直接 return（不提交）
  - 否则 `wlr_output_state_set_enabled()` + `wlr_output_commit_state()`；失败才打 "Failed to commit power mode change"
- 结合日志：12:26:31 出现过一次 `Atomic commit failed: Device or resource busy`，但 12:27:52/53 电源键事件时没有新的 commit 失败日志
- 待确认：`wlr-randr --on` 后画面是否恢复；若恢复则问题在 phosh/phoc 自动 unblank 路径，需开 G_MESSAGES_DEBUG=all 抓 "Request to set output power mode" 序列
- 推断候选：① phosh 状态机（self->active）与实际 power mode 不同步 ② wlroots/msm 提交 EBUSY 导致 enable 未生效 ③ phoc enabled 缓存判断提前 return

#### 用户确认：wlr-randr --on 后画面也没有恢复
- 排除"仅 phosh 状态机问题"：手动 enable 同样无效 → 问题在 phoc/wlroots/内核恢复路径
- 下一步验证三条分支：
  1. 开 G_MESSAGES_DEBUG=all 抓 phoc 的 "Request to set output power mode"/"Atomic commit"/"swapchain/buffer" 日志
  2. 带 mode 的强制开启 `wlr-randr --output DSI-1 --on --mode 1080x2400`，看是否恢复（区分"无 mode 的 enable 提交"缺陷）
  3. 灰光状态读 `/sys/kernel/debug/dri/1/kms`，确认内核侧 CRTC/plane 是否真的 active
- 若 kms 显示 CRTC active 但屏幕无图 → 面板 unprepare→prepare 后未真正点亮，需内核侧加日志/时序修复

#### 关键证据（debug 日志 + KMS dump）：compositor 侧完全成功
- `wlr-randr --on --mode 1080x2400` 返回成功，但画面不恢复
- phoc debug（G_MESSAGES_DEBUG=all）12:41:17/18：
  - `Request to set output power mode ... to 0` ×2，然后 `to 1`
  - `Attaching empty buffer to output for modeset` → `Choosing primary buffer format XR24` → `Testing swapchain` → `Allocating new swapchain buffer`（GBM COMPRESSED）→ `Created GL FBO`
  - 无 commit 失败、无 swapchain 失败
- 内核 KMS dump（失败状态下，12:40:57）：`dsi0_ctrl 0x0 = 0x000001f3`（ENABLE+VIDEO_MODE 等位为 1）→ DSI host 认为自己正在输出视频流；dsi0_phy/dsi0_pll/dsi0_lane 寄存器均有值
- 结论：wlroots/phoc/DSI host 都认为在正常输出，唯独面板不显示 → 高度怀疑面板处于 sleep-in（0x10）未真正重新初始化，或 DSC/视频参数未重新配置
- 下一步低成本验证：
  1. sysfs legacy DPMS 开关 `echo Off/On > /sys/class/drm/card1-DSI-1/dpms` 看是否恢复
  2. grim 截图 + 文件大小判断 compositor 是否在渲染黑帧
  3. 屏摄确认是纯黑还是暗色锁屏
- 如仍失败 → 内核侧给 panel prepare/unprepare、dsi host enable、PLL lock 加打印，重编验证

#### 用户执行：dpms sysfs 被拒（非 DRM master）；apt preferences 损坏已修；grim 截图 42KB
- `echo Off > /sys/class/drm/card1-DSI-1/dpms` → Permission denied（drm_sysfs 要求调用者是 DRM master，phoc 占着，root 也不行）→ 该路径作废
- apt 失败根因：`/etc/apt/preferences.d/no-ubuntu-firefox-snap` 缺 Package 头（文件内容其实是合法 pin，但报 Invalid record）→ 已 rm，grim 1.4.0 安装成功
- `grim /tmp/shot.png` 成功，文件 42,504 B（1080x2400 PNG，42KB 说明不是纯黑帧，compositor 有实际渲染内容）
- 待确认：当前屏幕状态（正常/灰光）、灰光下 `systemctl restart phosh.service` 是否恢复画面、屏摄照片
- 若重启 phosh 能恢复 → 面板可被重新初始化，问题在 phoc DPMS 恢复时序；若不能 → 内核/面板层
- 备注：apt 的 preferences 文件删除后，19 个待升级包不受影响；后续可重建合法 pin 文件（可选）

#### 用户确认：重启 phosh 也无法恢复；灰光=只亮背光
- 排除 phoc 提交/状态机（grim 有内容、phoc 日志显示 power mode 0→1 与 buffer 分配全成功）
- 结论：面板在 unprepare→prepare 后没有被真正点亮（或初始化失败但未上报），需要内核侧证据
- 内核侧动作（已实施）：
  - 新增 `patches/patch_panel_wake.py`：在 panel-csot-nt36672c.c 中加
    ① prepare/unprepare 的 dev_info ② 每次 init 后读 DCS 0x0a 电源模式并打印
    ③ vddio 上电后延时 10ms 再复位 ④ sleep-in/out 等待 70ms→120ms
  - 已备份 panel-csot-nt36672c.c → .bak-wake，build-gauguin.sh → .bak-panel
  - build-gauguin.sh 新增 "2.6/6 面板唤醒补丁" 步骤（幂等），bash -n 通过
  - 正在后台重编 7.3.7，产物将复制为 out/boot-panel1.img
- 待用户：刷机后复现息屏→唤醒，抓 `dmesg | grep -iE "panel (prepare|unprepare|power mode)"`

#### 面板唤醒诊断内核构建完成
- `bash scripts/build-gauguin.sh 7.3.7` 退出码 0，boot.img 42,696,704 B（Dec 12 20:48）
- vmlinux 与 boot.img 内均能 grep 到 `panel prepare: init start` / `panel power mode` → 补丁已编入
- 产物：out/boot-panel1.img（sha256 d46ce567…），已复制到工作目录 out/ 并同步 dtb
- 刷机命令：`fastboot flash boot out/boot-panel1.img` + `fastboot reboot`
- 验证点：息屏→唤醒后 `dmesg | grep -iE "panel (prepare|unprepare|power mode)"` 是否成对出现、after-init 的 0x0a 是否为正常模式（0x9c 一类）而非 0x08 sleep-in

#### 用户新需求：内核加 squashfs 等模块，准备装应用
- 现状核查：SQUASHFS=m、OVERLAY_FS=m、FUSE_FS=m，而 rootfs 没有 /lib/modules → 模块形式不可用，必须内建
- 已改 build-gauguin.sh（备份 .bak-apps），新增应用安装支持配置：
  - SQUASHFS 及 ZLIB/XZ/ZSTD/LZO/LZ4 解压全部 =y
  - OVERLAY_FS=y、FUSE_FS=y
  - SECURITY_APPARMOR=y，CONFIG_LSM 加入 apparmor（snapd 必需）
  - 命名空间（USER/PID/NET/UTS/IPC_NS）与 CGROUPS 本来已是 =y
- 面板唤醒补丁仍在（2.6 步骤），本次构建同时包含
- 正在后台构建，产物将另存为 out/boot-apps1.img

#### boot-apps1 构建完成
- 配置校验全部通过：SQUASHFS=y（ZLIB/XZ/ZSTD/LZO/LZ4 全 y）、OVERLAY_FS=y、FUSE_FS=y、SECURITY_APPARMOR=y、CONFIG_LSM 含 apparmor
- boot.img 43,769,856 B（Dec 12 20:52）→ out/boot-apps1.img（sha256 40c0b11b…），已复制到工作目录
- 镜像内仍含面板唤醒诊断字符串（补丁在 2.6 步骤，随本次构建一起生效）
- 待用户刷入后验证：`/proc/filesystems` 出现 squashfs/overlay/fuse；`/sys/kernel/security/apparmor` 存在；顺便复现息屏测试面板日志

#### boot-apps1 验证通过；发现面板驱动打错文件（关键）
- 用户验证：`/proc/filesystems` 有 squashfs/fuse/fuseblk/fusectl/overlay，`/sys/kernel/security/apparmor` 存在 → 应用安装所需内核能力就绪
- 但 `dmesg | grep -iE "panel (prepare|unprepare|power mode)"` **为空**
- 根因：DTS 里面板 compatible 实际是 `tianma,nt36672c`（DTS L321），绑定的是 panel-tianma-nt36672c.c；此前唤醒诊断补丁打在 panel-csot-nt36672c.c（并未被使用）
- 处理：
  - patch_panel_wake.py 重写为通用版（自动识别 nt36672c_csot / nt36672c_tianma 前缀），支持 csot+tianma
  - 已给 panel-tianma-nt36672c.c 打补丁（备份 .bak-wake）：prepare/unprepare 日志 + DCS 0x0a 读回 + vddio 稳定延时 10ms + sleep-in/out 等待 120ms（2 处）
  - build-gauguin.sh 的 2.6 步骤扩展为同时处理两颗驱动（PANEL_TM），bash -n 通过
  - 正在后台重编，产物将存为 out/boot-apps2.img

#### boot-apps2 构建完成（含天马面板诊断）
- boot.img 43,769,856 B（Dec 12 20:55），内含 `panel prepare: init start` 字符串
- 导出 out/boot-apps2.img，sha256 4bdb7c5dc1ea2d044c12e4ee0bed3b91af0527ae86bbd7019b0173fed8ebf8c3，已复制到工作目录
- 待用户刷入后：息屏→唤醒，执行 `dmesg | grep -iE "panel (prepare|unprepare|power mode)"`，按 after-init 的 0x0a 值判断面板是否退出 sleep-in

#### 用户回传 boot-apps2 日志：唤醒后面板 DCS 读回失败（决定性证据）
```
[1.474] panel prepare: init start
[1.657] panel power mode (after-init): 0x9c ret=1   ← 开机正常（normal mode）
[1.688] panel power mode (after-pps):  0x9c ret=1
[27.57] panel unprepare: enter
[27.71] panel power mode (after-off): 0x08 ret=1    ← 正确进入 sleep-in
[28.64] panel prepare: init start
[28.83] panel power mode (after-init): 0x00 ret=0   ← 唤醒后读不到任何数据
[28.86] panel power mode (after-pps):  0x00 ret=0
```
- 结论：DPMS 开屏确实重新走了面板 prepare，但重新上电后面板完全不响应 DCS 读
  → 面板供电没恢复（vddio），或重新上电后复位/时序不足，或 DSI host 尚未真正使能
- PLL 锁失败会在 dsi_pll_10nm_lock_status 里打 "DSI PLL lock failed"，本次未出现 → PLL 大概率正常
- 处理（v2 补丁，已实施）：
  - panel 驱动：打印 regulator_is_enabled/voltage；初始化改为最多 3 次重试（每次复位+init 后读 0x0a，读到非 0x08 才停）
  - dsi_manager.c：pre_enable/post_disable 增加 dev_info（确认 host 使能与面板 prepare 的先后）
  - patch_panel_wake.py 升级为 v2（marker: gauguin panel wake debug v2），csot/tianma 两颗驱动均已重打
  - build-gauguin.sh 增加 patch_dsi_trace.py 步骤，bash -n 通过
- 正在构建 boot-apps3.img

#### boot-apps3 构建完成
- boot.img 43,769,856 B（Dec 12 21:02），镜像内含 `panel prepare: attempt` 与 `DSI pre_enable: host enabled` 字符串
- 导出 out/boot-apps3.img（sha256 ee272fffab17d48d021a89791babe667bb8318de5267f5f6d8ae8fd3a78064d7），已复制到工作目录
- 待用户刷入后验证：
  - `dmesg | grep -iE "panel (prepare|unprepare|power mode|still asleep|vddio)"`
  - `dmesg | grep -i "DSI pre_enable\|DSI post_disable"`
- 若重试自愈（第 2/3 次读到 0x9c）→ 说明时序问题，固化重试即可；若三次仍 0x00 → 看 vddio voltage 与 DSI 时序日志判断供电或 host 使能顺序

#### 用户回传 boot-apps3 日志：供电正常、时序正确，但面板三次重试均无响应
```
[1.337] vddio enabled=1 voltage=1896000 uV → attempt 1 → 0x9c ✔
[20.12] unprepare → after-off 0x08 ✔
[20.26] DSI post_disable enter → phy off ✔（面板先 unprepare，host 后关）
[20.93] DSI pre_enable enter → host enabled（20.95）
[20.95] panel prepare vddio enabled=1 voltage=1896000 uV → attempt 1/2/3 全部 pm=0x00 ret=0
```
- 关键排除项：供电宣告正常且电压与开机一致；host 使能在面板 prepare 之前（顺序正确）；无 PLL 错误
- 结论：面板控制器重新上电后完全不回应（不是 DCS 状态问题，是通信/复位时序问题）
- 处理（v3 补丁）：
  - 复位脉冲由"断言 1ms、释放后 10ms"加强为"断言 10ms、释放后 120ms"
  - 重试之间增加 vddio 冷启动（disable 50ms → enable → 20ms）
  - 新增 patches/patch_panel_reset.py（marker: gauguin panel reset timing v1），已应用到 csot+tianma，build-gauguin.sh 已挂接并通过 bash -n
- 正在构建 boot-apps4.img；若仍失败，下一步查面板 reset GPIO 实际电平/是否需要建模 vddi 或 bias 上电序列

#### boot-apps4 构建完成
- boot.img 43,769,856 B（Dec 12 21:05）→ out/boot-apps4.img（sha256 8ccdddbe8f4c33d1d4db4cb48a034efb5c2ec3cda5a953fcd1e2b77f23419a70），已复制到工作目录
- 内容：复位脉冲 10ms 断言 + 120ms 释放等待；重试间 vddio 冷启动（disable 50ms → enable → 20ms）；三次重试与全部日志保留
- 待用户刷入验证 attempt 1/2/3 是否有一次读到 0x9c 且屏幕恢复

#### 用户回传（疑似仍运行 apps3，apps4 未生效）
- 唤醒后 attempt 1（24.84）→ still asleep（25.17）→ attempt 2（25.18）→ still asleep（25.62）→ attempt 3（25.63，之后无输出）
- 时间分析：attempt1 失败到 attempt2 只隔 10ms，而 apps4 的冷启动（50ms 断电 + 20ms 上电）与复位（10ms 断言 + 120ms 释放）应带来 ≥200ms 间隔 → 运行中的内核仍是 apps3 的循环
- 源码核对：panel-tianma-nt36672c.c 中 reset 已是 10ms/120ms，重试前有 cold power cycle；panel-tianma-nt36672c.o 时间 21:04，boot-apps4.img 21:05 → 镜像本身正确
- 结论：大概率未刷入 apps4 或刷的不是该文件；需要用户确认内核构建时间（dmesg 头）并重新刷入

#### apps4 生效（#65 21:05）后仍失败；定位到初始化序列顺序问题
- 用户刷入 apps4 后：尝试 1/2/3 全部 pm=0x00 ret=0；dmesg tail 出现 `msm_dsi_host_cmd_rx:Invalid response cmd`
- `Invalid response cmd` 说明 DSI 收到了数据但首字节不是合法 DCS 响应（实际是零/垃圾）→ 面板没有真正应答
- **根因假设（关键）**：panel-tianma-nt36672c.c 的 on() 序列来自 vendor DTS，`mipi_dsi_dcs_exit_sleep_mode_multi`(0x11) 在**序列末尾**（L265，后面仅 0x29），前面约 200 条页切换/配置命令
  - 开机能显示：bootloader 已经把面板点亮、处于 normal mode，配置命令都被接受
  - DPMS 关屏/重新上电后：面板处于 sleep-in，会忽略 0x11 之前的配置写入；末尾 0x11 才唤醒，但配置已丢失 → 黑屏、读回垃圾
- 修复：新增 patches/patch_panel_sleepout.py（marker: gauguin panel sleep-out first v1），在每次 reset 之后、vendor 序列之前发送 exit_sleep_mode + 120ms
- 已应用到 csot+tianma，build-gauguin.sh 已挂接并通过 bash -n；正在构建 boot-apps5.img

#### boot-apps5 构建完成（sleep-out 优先修复）
- boot.img 43,769,856 B（Dec 12 21:10）→ out/boot-apps5.img（sha256 285e0f6848bf27097200fc03c6dfd6ccafba6730f9d87800824c84d986745c01）
- 源码确认 panel-tianma-nt36672c.c L324 有 `gauguin panel sleep-out first v1: wake panel before init`
- 待用户刷入后息屏→唤醒验证：attempt 1 后 after-init 应读到 0x9c 且屏幕恢复

#### apps5（sleep-out 优先）仍失败 → 转向供电/复位假设
- 用户回传：开机 0x9c 正常（init 时间因 +120ms 变长到 ~450ms）；唤醒三次 attempt 仍全部 pm=0x00
- 说明"先发 0x11 唤醒"不是根因（或不是唯一根因）
- 新假设：DPMS 关屏时 `regulator_disable(vddio)` 后重新 `regulator_enable` 实际未恢复供电（regulator 框架 enabled 只反映计数）
- 新增 patches/patch_panel_keep_power.py（marker: gauguin panel keep power v1）：
  1. unprepare 不再关闭 vddio（仅让面板 sleep-in）
  2. reset 脉冲后读回 GPIO 电平并打印，确认复位线实际状态
- 已应用到 csot+tianma，build-gauguin.sh 已挂接，bash -n 通过；正在构建 boot-apps6.img
- 判定：若保留供电后唤醒正常 → 供电重上电问题；若仍失败 → DSI 链路/PHY 重新使能问题

#### boot-apps6 构建完成（保电 + GPIO 读回）
- boot.img 43,769,856 B（Dec 12 21:13）→ out/boot-apps6.img（sha256 475ffb52f106cea69415265c4c4d00419f1b3f31aa241d60a60afbcb58bb1de7）
- 镜像内含 `panel reset gpio level` 字符串
- 待用户刷入验证：唤醒后是否第一轮就读到 0x9c、reset gpio level 是否按 0/1 变化

#### apps6 保电实验：唤醒仍失败 → 排除供电因素
- 用户回传：保留 vddio 供电（unprepare 不关电）后，唤醒 attempt1 仍 pm=0x00、三轮回读均失败
- 面板在全程不断电的情况下依然不响应 → **排除"vddio 重新上电失败"这一假设**
- 同时发现 GPIO 读回日志打印成字面量 `%d`：补丁里写成 `%%d`，未真正代入值（本轮未拿到电平）
- 方向收敛：面板有电、复位脉冲已发、exit_sleep 已提前 → 高度怀疑 DSI link 重新使能后命令传输异常（时钟/PHY 配置与开机不一致）
- apps7 计划：
  1. 恢复 unprepare 正常关电（撤销保电实验）
  2. 修复 GPIO 日志（%d）并加幂等 marker
  3. 新增 patch_dsi_clock_trace.py：PHY enable 打印 bitclk/escclk、PLL vco_prepare 目标频率、PLL 锁定状态寄存器
- 首次构建因 GPIO 补丁缺 marker 导致脚本 grep 校验失败 → 已修脚本、还原源码重编

#### boot-apps7 构建完成
- boot.img 43,769,856 B（Dec 12 21:16）→ out/boot-apps7.img（sha256 843a5da28b68bf5b69f490d91b3c83e6f40aa86c008772732a4663602df19a61）
- 镜像内含 `panel reset gpio level` 与 `DSI PHY enable` 字符串，两条诊断均已编入
- 内容：恢复 unprepare 正常关电 + 修复 GPIO 电平打印 + DSI PHY 时钟请求/PLL vco 目标频率/PLL 锁定状态日志
- 待用户刷入后对比开机与唤醒的 bitclk / vco rate / PLL 锁定状态

#### apps7 结果：时钟/复位全部一致，问题锁定在"面板重新初始化链路"
- 开机：`PHY enable bitclk=860427832 escclk=19200000`；`vco_prepare current_rate=1720855517`；`PLL(0) locked status=0x00000011`
- 唤醒（18.70）：bitclk/escclk 完全相同；vco rate 相同；PLL 同样 locked 0x11
- `panel reset gpio level=0`（两次都是释放状态，ACTIVE_LOW 正常）
- 供电、复位、时钟、PLL 全部与开机一致，但唤醒后 DCS 读仍返回无效响应 → 问题在"面板从 sleep/断电恢复后重新接受 DCS"这一环节（可能与 msm 在 video 会话后切命令模式有关，非本项目短时间可解）
- 决策：先做可用性 workaround —— 面板保活：
  - unprepare 只发 0x28（display off），不发 0x10、不复位、不断电
  - prepare 首次走完整初始化，之后只发 0x29（display on）
  - 新增 patches/patch_panel_keepalive.py（marker: gauguin panel keepalive v1），已应用并挂入 build-gauguin.sh（2.6 步骤）
- 正在构建 boot-apps8.img；代价是面板常供电（功耗略高），根因后续再查

#### boot-apps8 构建完成（面板保活 workaround）
- boot.img 43,769,856 B（Dec 12 21:19）→ out/boot-apps8.img（sha256 f0e4365709e26070b0591e793938d2ce54ccfd04b578c6e77412f6beefdb14ac）
- 镜像内含 `keepalive, display on only` 字符串，保活补丁已编入
- 待用户刷入后验证：息屏→唤醒画面是否直接恢复、`dmesg | grep -i keepalive` 是否出现
- 若验证通过：收敛调试日志、把保活确认为正式方案，并记录功耗代价与后续根因待办

#### apps8（0x28/0x29 保活）仍只亮背光 → DCS 在 video 会话后彻底不可用
- 用户回传：息屏时 `keepalive, display off only`、唤醒时 `keepalive, display on only` 均打印，但屏幕仍只有背光
- 说明 0x28 生效（面板 display off），0x29 失败（DCS 无法再下发）→ 印证"video 会话后 DCS 命令不可用"
- 方案升级：DPMS 全空操作——面板首次初始化后不再发送任何 DCS：
  - unprepare 直接返回（不发 0x28、不复位、不断电）
  - prepare 已初始化时直接返回
  - 息屏/唤醒完全依赖 CRTC 关开 + 视频流恢复，屏幕由背光控制
- 新增 patches/patch_panel_noop_dpms.py（marker: gauguin panel noop dpms v1），已应用并挂入构建脚本
- 正在构建 boot-apps9.img

#### boot-apps9 构建完成（DPMS 全空操作）
- boot.img 43,769,856 B（Dec 12 21:23）→ out/boot-apps9.img（sha256 c31555b253dfe350d16797737f97a65afbb60aa3610fa4e4cb7584f9d8ca4b02）
- 镜像内含 `noop, panel kept initialized`（prepare/unprepare 各一处）
- 待用户刷入验证息屏→唤醒画面是否随 CRTC 重新使能恢复

#### apps9（DPMS 全空操作）仍只亮背光 → 问题在 msm 显示管线重新使能
- 用户回传：unprepare/prepare 均为 noop（面板初始化后完全未被动过），唤醒仍是只有背光
- 结论：**面板不是根因**；问题在 CRTC/DSI/DPU 关闭后重新使能时视频输出无效（面板保持初始化也黑）
- 下一步在失败状态下做两个恢复能力测试：
  1. `wlr-randr --output DSI-1 --off` → `--on --mode 1080x2400`（强制带 mode 的完整提交）
  2. `chvt 1; sleep 1; chvt 7`（VT 切换，触发 DRM master 重新获取与完整 modeset）
- 同时抓 `dmesg | tail -40` 查找 dpu/atomic/timeout 报错
- 判定：
  - 任一测试能恢复 → compositor/wlroots 提交状态问题，可做唤醒后自动重配的 workaround
  - 都恢复不了 → msm 内核 DPU/DSI re-enable 缺陷，需要针对性修内核

#### apps9 失败状态测试：DPU 资源分配报错暴露
- `wlr-randr --off` 成功，但随后 `--on` 报 `failed to connect to display`（疑似 phoc 在输出全关后退出/重启）
- `chvt 1/7` 无法恢复
- dmesg 关键错误：
  - `[drm:dpu_rm_reserve] [dpu error]failed to reserve hw resources: -119`（-ENAVAIL）
  - `_dpu_rm_check_lm_and_get_connected_blks: LM_1, invalid DSPP_-1`（sm6350 只有 LM_0 带 DSPP，LM_1 dspp=0=无）
  - `_dpu_rm_make_reservation: unable to find appropriate mixers`
  - `[drm:dpu_crtc_get_vblank_counter] *ERROR* no encoder found for crtc 1`
- 查到的上游修正：Dmitry Baryshkov 2026-01 系列 [PATCH 0/2] drm/msm/dpu: improve LM allocation（DSPP-less LM 优先），已进入 msm-next；但该补丁解决的是"不需要 DSPP 的 CRTC 抢占 DSPP LM"，与本机 DSC CRTC 找不到 DSPP LM 的现象不完全对应
- 当前判断：DSC 拓扑需要 DSPP，重新使能时 DPU 资源分配失败 → 无扫描输出 → 黑屏；面板本身正常
- 可选方向：
  1. 改 phoc：电源键息屏时不禁用 CRTC（保持视频流），另用 logind 关背光 —— 需在本机编译 phoc（依赖较大、网络慢）
  2. 继续修内核 DPU 资源分配（DSPP/DSC re-enable）
  3. 暂缓息屏问题，先做其他功能

#### 用户决策：改 phoc 绕开 DPMS
- 选定方案：电源键息屏时不真正禁用 CRTC（保持视频流），背光单独关闭
- 为避免在本机重编 phoc（依赖大、网络慢），改为 **LD_PRELOAD 拦截 `wlr_output_commit_state`**：
  - 仅当 `state->committed` 含 ENABLED 且 output 已使能时拦截
  - 息屏：保存并写 0 到 `/sys/class/backlight/backlight/brightness`，跳过提交（返回 true）
  - 唤醒：恢复亮度，跳过提交；正常帧提交全部透传
  - 首次开机 enable（output 尚未使能）不拦截，保证正常点亮
- 待设备端确认：backlight brightness 权限（gauguin 是否可写）、gcc 与 libwlroots-dev 是否可安装
- 若 brightness 不可写：加 udev 规则 chgrp video + 0660（gauguin 在 video 组）

#### 用户提问：不修 DSI 对后续使用和"android 化"有影响吗
- 结论：这是 mainline msm DPU/DSC 的电源管理缺陷，不影响面板/DSI 本身能力，也不阻塞 Android 应用容器路线
- 日常使用影响：息屏后必须重启恢复，无法锁屏待机，属核心体验问题
- Android 化影响再评估（待用户澄清是 Waydroid/容器还是双系统）

#### 用户澄清：android 化 = 在现有内核上加 Android 适配层
- 该路线（Waydroid/Anbox 一类容器）显示走宿主 Wayland 合成器，不直接碰 DRM → DSI/DPU 缺陷不阻塞 Android 应用运行
- 但宿主息屏黑屏问题对容器同样生效，phoc 绕行方案依旧适用
- 真正需要补的内核项：CONFIG_ANDROID_BINDER_IPC / ANDROID_BINDERFS、ASHMEM 或 memfd、PSI 等；命名空间与 cgroups 已 =y
- 若走 libhybris/SurfaceFlinger 直通 DRM，才会直接踩 DPU re-enable 缺陷

#### 用户上传《Plan: Running Android on a Mainline Linux 7.3.6 Kernel（10T Lite/SM7225）》并请评估
- 已通读全文（277 行，Phases 0-7 + Waydroid + 风险/时间表）
- 对照实测状态给出的关键修正：
  1. 本机进度已远超计划：7.3.7 内核 + Phosh 桌面、触摸/显示/GPU(freedreno)/WiFi/BT/USB 串口全部可用，计划 Phase 0-4 基本完成
  2. 计划未预见显示栈两个真实缺陷：DCS 在 video 会话后失效、DPU 重新使能时 DSPP 资源分配失败（-ENAVAIL）→ 原生 AOSP 的 SurfaceFlinger/drm_hwcomposer 也走 DRM DPMS，息屏唤醒同样会黑屏；Waydroid 走宿主合成器则影响小
  3. ADSP sensor_process 周期性 fatal crash（约每 40s）会发热/刷日志，原生 Android 前需先抑制
  4. power_supply 为空（无电池/充电驱动）→ Android 电源管理/充电显示不可用，计划低估
  5. 本机实践：fastboot 只做过 `flash boot`；需先 `fastboot erase dtbo`；boot.img 用 header v2 + DTB offset 0x01f00000；`fastboot boot` 在本机 ABL 上未必可用
  6. Waydroid 需要内核项：ANDROID_BINDER_IPC/BINDERFS、ASHMEM 或 memfd、PSI；命名空间/cgroups 已 =y
  7. 时间表偏乐观但结构合理；AOSP 原生最大工作量在用户态（HAL/RIL/显示合成）与 modem 数据面（缺 IPA/rmnet）
- 结论建议：先 Waydroid 出可用 Android 环境；同时修 DPU/DCS 根因，原生 AOSP 作长期目标

#### 用户新计划：先修 DPU，并行做声音/电池/移动网络/通话/震动；并问社区进度对比
- 社区调研（pmOS wiki xiaomi-gauguin，2025-06 最后编辑）：
  - 分类 testing、Mainline=yes，但 Screen/Touchscreen/WiFi/Bluetooth/Battery/3D/Audio/Modem 全部标为 "Untested"
  - 硬件表标注：CS35L41 音频、BQ25970 充电、SMB1396、AW8624 触觉、NT36672C 面板、FTS 触摸，多数标 "no driver"
  - LOS 官方仍是 4.19 下游内核（Android 17 分支），与主线不是同一路线
  - 结论：就"主线 Linux"而言，本机进度（显示/触摸/GPU/WiFi/BT/Phosh）明显领先公开记录；电池/音频/通话/震动在公开主线里也没有可用实现
- DPU 修复下一步：利用 `dpu_kms_global_print_state`（atomic_print_state）导出 DRM state，在失败状态抓 `/sys/kernel/debug/dri/1/state` 分析 RM 分配（LM/DSPP/CRTC 归属）
- 并行项可行性初判：震动 AW8624 需新写 i2c 驱动（最容易）；充电 BQ25970 需驱动、电量计未知（难）；音频 CS35L41 + q6（中等偏难）；移动数据需 IPA/rmnet（难）；通话需 VOICE QMI+RIL+音频（最难）

#### DPU 现场：crtc-0 空占用 DSPP 的疑点
- 用户抓的 /sys/kernel/debug/dri/1/state（grep 摘要）：
  - crtc[67] crtc-0：connectors_changed=1、connector_mask=0、encoder_mask=0，但仍有 `dspp[0]=0`
  - crtc[68] crtc-1：connector_mask=1、encoder_mask=1（DSI-1），`dspp[0]=0`
  - connector[36] DSI-1 → crtc-1；connector[38] Writeback-1 → crtc=null
- 假设：无连接的 crtc-0 仍占用 DSPP_0（陈旧分配），crtc-1 重新使能时抢不到 DSPP → -ENAVAIL → 黑屏
- 用户随后重启导致 /tmp/drm-state.txt 丢失（/tmp 为 tmpfs），需在本次黑屏状态下重新抓取
- 用户追加需求：方向传感器（ICM4x6xx），优先级最后；主线有 icm42600 近亲驱动可参考

#### DRM state 解读更正：DPU 资源分配正常，非陈旧占用
- `resource mapping` 段：pingpong/mixer/ctl/dspp/dsc 均为 `68`（crtc-1）独占，其余块未映射；crtc-0(67) 在所有资源映射中均无归属
- crtc 状态里的 `lm[0]=0 dspp[0]=0` 是每 CRTC 的资源索引字段，不代表全局占用
- 结论：不存在"空 CRTC 占用 DSPP"；此前 `-ENAVAIL` 报错来自手动 wlr-randr --off/--on 操作，**正常电源键唤醒路径没有 DPU 报错**
- 因此"修 DPU"并不能解释/修复正常唤醒黑屏；真正剩下的可疑点仍是 DSI 控制器被拆除后 DCS 命令失效
- 新实验 apps10（构建中）：
  - dsi_manager.c：post_disable 直接跳过（host/PHY/irq 全部保活），之后的 pre_enable 直接返回
  - 面板驱动恢复标准流程（unprepare 发 0x28/0x10 并断电复位；prepare 先 0x11 再完整初始化）
  - 预期：控制器不复位 → 唤醒时 DCS 可用 → 面板正常点亮
  - 新增 patches/patch_dsi_keep_on.py（marker: gauguin dsi keep on v1），已挂入 build-gauguin.sh，keepalive/noop 两步已移除

#### boot-apps10 构建完成（DSI 保活）
- 首次构建失败：patch_dsi_keep_on.py 用 % 格式化包含 `%d` 的字符串导致 TypeError → 改为字符串拼接后修复
- boot.img 43,769,856 B（Dec 13 07:29）→ out/boot-apps10.img（sha256 304174012da37bc84ba2e6f28b627d62a8c6f0c703e43f7a85576c856a890f33）
- 镜像内含 `kept on, skip`（pre_enable/post_disable 各一处）
- 待用户刷入验证息屏→唤醒：期望 post_disable/pre_enable 均 skip，after-init 读到 0x9c 且屏幕恢复

#### apps10 验证成功：息屏唤醒画面恢复，但触摸失效
- 用户连续三次息屏/唤醒：每次 `post_disable/pre_enable kept on, skip`，`after-off 0x08`、`after-init 0x9c`，画面正常恢复
- 遗留：唤醒后无触控（锁屏界面按的，画面回来了但触摸没反应）
- 原因推断：触摸节点无独立 supply，与面板共用 vreg_l1e；面板 unprepare 的 `regulator_disable` 把触摸控制器一起断电，而触摸驱动不会重新 probe
- 修复：新增 patches/patch_panel_keep_vddio.py（marker: gauguin panel keep vddio v1），unprepare 只做 0x28/0x10 + 复位，不再关闭 vddio
- 已应用到 csot+tianma 并挂入构建脚本；正在构建 boot-apps11.img
- 残留优化：prepare 里 regulator_enable 每次都会加计数（长跑会泄漏），验证通过后改为按需使能或把供电交给触摸驱动管理

#### boot-apps11 构建完成（DSI 保活 + 面板保 vddio）
- boot.img 43,769,856 B（Dec 13 07:34）→ out/boot-apps11.img（sha256 b4319ec39f1f3de65f0f40640e890dd1e6424d4fc528431ff9bd34109a4d782f）
- 源码确认 panel-tianma-nt36672c.c L377 有 keep vddio 补丁，panel-tianma-nt36672c.o 07:33 已重编
- 注意：marker 在注释里不会出现在二进制中，之前用 grep 校验字符串的方式不适用
- 待用户刷入验证：息屏→唤醒后画面 + 触摸是否同时正常

#### 触摸仍然失效 → 根因定位到 NT36672C 固件重传机制
- 触摸驱动源码注释明确：该 MCU 只有在"显示正在运行"时上传固件才会开始扫描，vendor 驱动在 resume 路径里重传
- 现有驱动只在开机阶段重试（retries<8），scanning 一旦置 true 永不复位；DPMS 唤醒后不重新初始化 → 触摸死
- 修复：
  - 触摸驱动：新增 `novatek_nt36672c_display_event(bool on)`（EXPORT_SYMBOL_GPL），重置 scanning/retries；显示打开后约 1s 触发重传；重试条件增加 nvt_display_on 门控；probe 记录全局实例
  - 面板驱动（csot/tianma）：prepare 成功后通知 on，unprepare 末尾通知 off（weak 符号，触摸驱动缺失时自动跳过）
  - 新增 patch_touch_resume.py、patch_panel_touch_notify.py，均已挂入 build-gauguin.sh（触摸步骤在 apply_touch.py 之后执行，避免被 cp 覆盖）
- 正在构建 boot-apps12.img

#### boot-apps12 构建完成（触摸唤醒修复）
- boot.img 43,769,856 B（Dec 13 07:40）→ out/boot-apps12.img（sha256 4a75d4227bbdd41d3ae181dfa782306c5beadcfc6b502e5115d79298ace07fff）
- 二进制中确认存在 `novatek_nt36672c_display_event` 符号（2 处），面板通知 + 触摸重传补丁已编入
- 待用户刷入验证：息屏→唤醒→等 1~2 秒→触摸是否恢复；`dmesg | grep -iE "bring-up retry|touch ready"` 是否出现 scanning=1

#### 用户决策：触摸改 2 秒延迟 + GitHub 计划 + 并行写其他驱动
- 触摸：patch_touch_resume.py 升级 v2（marker: gauguin touch resume v2），等待从 1s 改为 2s（poll_ticks + 100）；build-apps13 完成
  - out/boot-apps13.img（43,769,856 B，sha256 ec9caf88ac8dbb7906db10d133cf50c3fde7954f5ed813041579eb94f0636944）
  - 源码确认 `touch resume v2` 与 `poll_ticks + 100` 已编入
- GitHub：账号 yao140514，公开仓库，内容由我决定，稍后自动上传；上传范围计划：patches/scripts/日志/README，排除 out 镜像与 rootfs
- 并行驱动开始：GitHub 代码搜索找到 AW8624 驱动源（LineageOS/android_kernel_xiaomi_surya，drivers/misc/aw8624_haptic：Kconfig/Makefile/aw8624.c 120KB/aw8624.h/aw8624_reg.h）
  - 已下载到 /home/yao14/gauguin/dl/aw8624
  - 移植难点：Android 风格 API（asm/uaccess.h、FW_ACTION_HOTPLUG、request_firmware_nowait 旧签名、i2c probe 旧签名、pm_qos），以及需要 vendor 固件 aw8624_*.bin
  - 下一步：DTS 找 i2c 总线（wiki 标注 i2c 2-005a），适配驱动到 7.3 并编译

#### apps13（触摸 2 秒延迟）验证 + 用户新增 USB 驱动需求
- 用户日志：37.7s 与 83.0s 唤醒后 `bring-up retry 1 ... scanning=1` → 触摸恢复；43.9s 一次首轮 scanning=0（后续重试补上）
- 2 秒等待更稳；如仍偶发慢，可把失败后的重试间隔从 4s 缩短到 1~2s
- 用户新增：等会做 USB 驱动（含义待澄清：OTG/主机模式 vs Android MTP/ADB 功能）

#### 用户选择：USB 两个都要，分阶段
- 阶段 1：OTG/主机模式（DWC3 双角色 + 角色切换）；阶段 2：Android USB 功能（MTP/ADB）
- 现状核查：配置已具备 XHCI/DWC3_DUAL_ROLE/TYPEC/USB_ROLE_SWITCH=y；DTS 中 usb_1_dwc3 为 dr_mode="peripheral"
- 风险：切到 host 会失去 USB 串口控制台（ttyGS0）和 USB 网络，必须先把 SSH over WiFi 作为安全后路
- 下一步：安装并验证 openssh-server（WiFi 可达）→ 再做 dr_mode=otg + role switch 测试镜像

#### SSH 直连打通（密钥登录）
- 用户已配好 SSH：root@192.168.0.49（WiFi DHCP，每次重启 IP 会变）
- 已在 WSL 生成 ed25519 密钥并用一次性 askpass 写入设备 authorized_keys；之后可用 `ssh -o BatchMode=yes root@192.168.0.49` 免密执行
- 密码未写入日志；一次性 askpass 脚本已删除
- 设备现状：内核 #74（apps13），WiFi 连接 ChinaNet-Yao，默认路由 192.168.0.1；usb0/usb1 为 ECM/RNDIS gadget 接口
- USB 主机模式依赖核查：
  - 无 /sys/class/usb_role（没有角色切换设备）
  - regulator_summary 无 5V VBUS/OTG boost（只有 PMIC LDO 与 3.0-3.99V vreg_bob）
  - 结论：OTG host 需要充电 IC（BQ25970/SMB1396）的 OTG boost 驱动，属于电池/充电驱动的前置；Android USB 功能（MTP/ADB）可先行
- 待定：给设备设静态 IP 或路由器 DHCP 保留，避免重启换 IP
































































### 2026-12-13 AW8624 触觉移植 + 静态 IP + 驱动优先级

**用户新指令**
- WiFi 改静态 IP 192.168.0.56（手动配置）
- 驱动优先级：AW8624 触觉（进行中）→ BQ25970 充电/OTG boost → 声音 → 移动网络 → USB host → Android USB 功能 → 通话 → 震动马达 → 传感器 → 指纹 → NFC → 摄像头（可选，模组本来半坏）

**静态 IP（已完成）**
- 探测：SSH 免密 root@192.168.0.49 可用，wlan0 = ChinaNet-Yao（DHCP）
- out/set_static_ip.sh：备份连接文件 → nmcli con mod ipv4.method manual / 192.168.0.56/24 / gw 192.168.0.1 / dns 192.168.0.1,223.5.5.5 → 后台 down/up
- 验证：192.168.0.56 生效（manual），旧 .49 超时；已 ssh-keyscan 登记新 host key
- 后续 SSH 一律用 root@192.168.0.56

**AW8624 触觉移植（驱动编译通过，DTS 已加，boot.img 构建中）**
- 源：LineageOS/android_kernel_xiaomi_surya drivers/misc/aw8624_haptic（aw8624.c 120KB + aw8624.h + aw8624_reg.h），存于 patches/aw8624/
- 下游 DTS 对照（src/arch/arm64/boot/dts/vendor/qcom/gauguin-sm6350.dtsi:226）：i2c10（下游 qupv3_se10_i2c = i2c@990000 = 主线 i2c10，gpio4/5）@0x5a，reset=tlmm 49，irq=tlmm 53，参数 vib_* 齐全
- patches/patch_aw8624_port.py（v2，幂等）适配 7.3.7：
  1. asm/uaccess.h → linux/uaccess.h
  2. of_gpio.h 已删除 → devm_gpiod_get_optional(dev,"reset",GPIOD_OUT_LOW) / (dev,"irq",GPIOD_IN) + gpiod_set_value_cansleep/gpiod_to_irq；结构体改 struct gpio_desc *，去掉 devm_gpio_request_one/devm_gpio_free
  3. pm_qos_add/remove_request → cpu_latency_qos_add/remove_request
  4. request_firmware_nowait 第二参数 FW_ACTION_HOTPLUG → true
  5. hrtimer_init 已删除 → hrtimer_setup(timer, fn, CLOCK_MONOTONIC, HRTIMER_MODE_REL)（4 处）
  6. do_gettimeofday 已删除 → ktime_get_real_ts64 + timespec64（tv_usec→tv_nsec/1000）
  7. i2c probe 去掉 id 参数；remove → void
  8. VIB_DEBUG 空宏 → do{}while(0)（修 -Wempty-body 报错）
  9. 禁用 ENABLE_PIN_CONTROL（走 gpiod，不依赖 pinctrl 状态）
  10. Kconfig/Makefile 注册 CONFIG_INPUT_AW8624（插在 AW86927 前，备份 .bak-aw8624）
- 编译验证：drivers/input/misc/aw8624.o 生成成功（950KB），CONFIG_INPUT_AW8624=y
- DTS 节点（patches/patch_aw8624_dts.py + patches/sm7225-xiaomi-gauguin.dts）：&i2c10 { status=okay; clock-frequency=400000; haptics@5a { compatible="awinic,aw8624_haptic"; reg=<0x5a>; reset-gpios=<&tlmm 49 GPIO_ACTIVE_HIGH>; irq-gpios=<&tlmm 53 GPIO_ACTIVE_HIGH>; 标量 vib_* 参数 } }；dtb 编译通过
- build-gauguin.sh 新增 2.8/6 步骤（patch_aw8624_dts.py + patch_aw8624_port.py + config 校验），bash -n 通过

**固件（aw8624_haptic.bin）提取——设备卡住待重启**
- vendor 驱动 RAM 模式需要 /lib/firmware/aw8624_haptic.bin，Ubuntu rootfs 内没有
- 设备无 lpunpack（Ubuntu 的 android-sdk-libsparse-utils 只含 sparse 工具）
- 自写 out/lp_extract.py 解析 super LP metadata：geometry@4096，header@0x3000（v10.0，header_size=128）
  - 分区表：system 1142.1MiB / vendor 1254.6MiB / product 2431.9MiB / odm 1.8MiB / system_ext 555.5MiB
- 提取 vendor 到 /tmp/vendor.img 时发现 /tmp 是 tmpfs(2.7G)，1.25G 写入后设备 SSH 无响应（ping 通、banner exchange 超时）→ 需用户重启设备；重启后改为流式（ssh+dd 直接落 WSL）或写 /root
- 待办：重启后解析 vendor extent 物理偏移 → dd 出 vendor.img → 挂载/debugfs 提取 aw8624_haptic.bin → 放到 rootfs /lib/firmware/

**下一步**
1. 等 boot-apps14.img 构建完成（含 AW8624）
2. 用户重启设备 → 恢复 SSH → 提取触觉固件
3. 刷 boot.img 验证 dmesg: aw8624 probe / chipid
4. 之后按顺序：BQ25970 充电/OTG → 声音 → 移动网络 → USB host → Android USB

### 2026-12-13 续：AW8624 固件提取 + 含固件镜像

**设备重启恢复**
- 重启后 SSH 恢复，静态 IP 192.168.0.56 持久生效
- 清理了上次遗留的 /tmp/vendor.img（tmpfs 内存盘问题解除，free 4.1G）

**vendor 固件提取（不占内存的方式）**
- 新版 lp_extract.py 加 --extents 模式：只打印物理 extent（sector/count），不写文件
- vendor extent: sector=2341888, count=2569496（≈1.25GiB），offset=1199046656
- 设备上 loop 带 offset 挂载（losetup -o / --sizelimit，mount -t ext4 ro）——
  注意 `losetup -f --show -o ...` 组合失败，改为显式 /dev/loop7 成功
- 从 /mnt/vimg/firmware/ 提取：
  - aw8624_haptic.bin（6115 B，RAM 固件）
  - aw8624_rtp.bin（120000 B，杂项）
- 已复制到设备 /lib/firmware/、WSL dl/aw8624/、工作区 patches/firmware/
- 卸载 + losetup -d 清理完成

**固件打包进 initramfs**
- 关键：aw8624 驱动内建（=y），probe 早于 rootfs 挂载，固件必须在 initramfs 里
- build-gauguin.sh 初始化 ramfs 段新增 AW8624 固件拷贝（幂等）
- 重新构建产物：
  - out/boot-apps15.img 43,855,872 B
  - sha256 194f108af8f3fe8d05b100e9409a823b6a68ede20168cd7ad704376c83e8beb2
  - initramfs 内含 lib/firmware/aw8624_haptic.bin + aw8624_rtp.bin（cpio -t 验证）
- 刷机：fastboot flash boot out\boot-apps15.img

**待验证（用户刷机后）**
- dmesg | grep -i aw8624：read_chipid / probe / loaded aw8624_haptic.bin
- /sys/class/input 下出现 input 设备（aw8624_haptic 或 qti-haptics）
- 用 sysfs 属性或 fftest 触发震动

**备注：RTP 固件名**
- 驱动 rtp_name 数组用 osc_rtp_24K_5s.bin / AcousticGuitar_RTP.bin 等，非 aw8624_rtp.bin；
  aw8624_rtp.bin 是否被使用待确认（不影响 RAM 模式震动）

### 2026-12-13 续：boot 分区 dd 刷写 + AW8624 点亮

**dd 刷写方案（已验证可行，替代 fastboot）**
- boot 分区 = /dev/disk/by-partlabel/boot -> /dev/sde55（LUN5，128MB）
- 流程脚本 out/flash_boot_dd.sh：
  1) dd 备份当前 boot 分区到 /root/boot-sde55-backup-<时间>.img（128MB，conv=fsync）
  2) scp 新镜像到 /root/，sha256 比对
  3) dd if=镜像 of=/dev/sde55 bs=4M conv=fsync
  4) 回读校验：dd if=/dev/sde55 bs=512 count=(镜像字节/512) | sha256sum，与源文件一致
- 结论：SSH + dd 刷 boot 完全等价 fastboot flash boot，回读 sha256 一致，可放心用
- 已刷入 boot-apps15.img（含 AW8624 固件），回读校验通过

**第一次验证：驱动加载但 i2c 总线缺失**
- dmesg 只有 "aw8624 driver version v1.0.9"，/sys/bus/i2c/devices 为空
- 根因：i2c10 的父控制器 qupv3_id_1: geniqup@9c0000 在 sm6350.dtsi 中 status=disabled，
  只把子节点 i2c10 设 okay 不会 probe
- 修复：patches/patch_qupv3_i2c_dts.py —— 追加 &qupv3_id_1 { status = "okay"; }
  已加入 build-gauguin.sh 2.8 步骤（幂等 grep 校验）
- gpio4/5（i2c10 SCL/SDA）无其他使用者，无冲突

**第二次验证（boot-apps16.img）：全部通过**
- 产物 out/boot-apps16.img 43,855,872 B，sha256 d7ac352ce1308fdc9ef1eebd03432228009dbb6a8f2e3c2c1101e8e0388e7978
- dd 刷入 + 回读校验一致 + reboot，108 秒后 SSH 恢复
- dmesg 关键行：
  - aw8624_haptic 0-005a: reset/irq gpio provided ok
  - aw8624_read_chipid: aw8624 detected（I2C 通信正常）
  - aw8624_haptic_read_f0 f0=2030（预期 2050，偏差 1%）
  - final trim_lra=0x3c
  - probe completed successfully
  - aw8624_ram_loaded: loaded aw8624_haptic.bin - size 6115，check sum pass 0xdc13
  - fw update complete
- /sys/bus/i2c/devices/0-005a/ 出现完整属性组（activate/duration/index/seq/loop/f0/reg/...）
- input: qti-haptics = /dev/input/event2（FF 设备，input2）
- 播放测试：activate_mode=3（RAM_LOOP）+ duration=1000 + activate=1 →
  dmesg: aw8624_haptic_stop playing,reg glb_state=0x07（芯片确在驱动 LRA）
- 已知小问题：osc_rtp_24K_5s.bin 缺失（-2），只影响 RTP/音乐伴振，不影响基本震动

**手动测试命令（设备上）**
echo 3 > /sys/bus/i2c/devices/0-005a/activate_mode
echo 800 > /sys/bus/i2c/devices/0-005a/duration
echo 1 > /sys/bus/i2c/devices/0-005a/activate
（停止：echo 0 > activate）

**下一步**：BQ25970/SMB1398 充电 + OTG boost（i2c10 同一总线，下游 DTS 已确认 smb1398@0x0b）

### 2026-12-13 下午：WiFi 丢失事故与根治（重要）

**现象**
- 刷入含 PM7250B DTS 的 boot-apps18.img 后，重启 WiFi 完全消失（wlan0 不存在）
- 回滚 pm7250b 节点（apps19/apps20）仍不恢复

**诊断路径**
1. USB 网络（192.168.137.2 / 172.16.42.1）从 WSL 全部端口"connected 无 banner" → 实为 Clash TUN 劫持；Windows 侧 Get-PnpDevice 显示 RNDIS/CDC ECM 均 Error（驱动未装）
2. 改用 USB 串口 COM25（ttyGS0，115200）作为唯一可靠通道，写了 out/serial_io.ps1 执行命令
3. `dmesg | grep ath10k` 完全无输出；/sys/bus/platform/devices/18800000.wifi 已绑定 ath10k_snoc 但无 wlan0
4. ADSP 每 40s crash（sensor_process PD watchdog），并伴随 "failed to announce new service"
5. 对比 apps17 与 apps20 的 dtb（设备 /sys/firmware/fdt vs out/，dtc 反编译）：
   - apps20 **缺 reserved-memory/rmtfs@efe01000**（ADSP/modem 共享内存通道）
   - apps20 的 /memory@80000000 只有 size=0（缺 6GB 实际内存布局）
   - 根因：这两个节点是早期手工加在内核树 DTS 里的，从未同步到 patches 基线；
     我用 patches 基线重建 DTS 时丢失

**修复**
- 新增 patches/patch_memory_dts.py（幂等）：
  - &{/memory@80000000}: ddr_device_type=<7>, reg 三段（0x80000000+0x3cc00000, 0x1_00000000+0x1_00000000, 0xc0000000+0x40000000）
  - &reserved_memory: rmtfs@efe01000 (0xefe01000, 0x600000, client-id=1, vmid=15)
- build-gauguin.sh 2 段新增该补丁（grep 校验）
- patches/sm7225-xiaomi-gauguin.dts 已更新为"完整可重建基线"（562 行，含 aw8624/qupv3_id_1/rmtfs）

**验证（boot-apps21.img, sha256 a9db36f4…3289）**
- wlan0 = 192.168.0.56 正常，36s 完成启动
- rmtfs@efe01000 出现在 devicetree
- **ADSP crash 计数 = 0**（此前每 40s 崩一次）→ rmtfs 缺失正是 ADSP sensor PD 崩溃的真因
- aw8624 chipid detected 正常

**重要经验**
- patches 基线必须与内核树 DTS 完全一致，否则重建丢节点
- 改动 DTS 后必须核对 reserved-memory（rmtfs/smem/mpss）与 /memory，这些是 ADSP/modem/WiFi 的命脉
- 回滚点：out/boot-apps17.img（WiFi 正常、触摸 v3、AW8624）
- 刷机通道：WiFi 通时用 out/flash_boot_dd.sh（dd + 回读校验）；WiFi 断时用串口 reboot bootloader + fastboot flash boot

**PM7250B / OTG 状态**
- SPMI SID 2 上声明 pmic 节点后 vbus 注册返回 -22（父节点无 regmap）
- 主线没有通用 "qcom,spmi-pmic" 驱动为 pmic@SID 建 regmap，需要确认正确 SID 或改用其他方式
- 暂缓，待重新评估

### 2026-12-13 续：OTG 5V 软件链路打通

**PM7250B SID 确认**
- SPMI 实枚举：0-00/0-01 = pm6350，0-04/0-05 = pm6150l，与主线 SID 定义一致
- 之前 vbus 注册 -22 不是 SID 错：regmap 缺失会是 -ENOENT，-22 来自 regulator_register
- 真因：qcom_usb_vbus 的 pm8150b 资源是固定 5V（n_voltages=0），
  DTS 里设 regulator-min/max-microvolt 让校验失败
- v4：去掉 min/max，只留 pmic@2 + usb-vbus-regulator@1100 → usb_vbus 注册成功

**userspace 控制（v5）**
- 新增 CONFIG_REGULATOR_USERSPACE_CONSUMER=y
- DTS 加 /regulator-otg-vbus（compatible "regulator-output", vout-supply = <&pm7250b_vbus>）
- sysfs 开关：/sys/devices/platform/regulator-otg-vbus/state（1=开，0=关）

**实测（boot-apps23.img, sha256 89cb9cf3…871c）**
- 脉冲测试 1.5s：
  before: otg=disabled vbus_state=disabled use=0
  during: otg=enabled  vbus_state=enabled  use=1
  after:  已关闭，无错误日志
- 结论：SMB5 的 OTG 使能寄存器读写正常，软件链路完整
- WiFi 正常、ADSP crash=0
- 触摸日志正常：reports/touches 持续增长（469 touches），int=0（中断未用，轮询模式）

**下一步（USB host）**
1. DTS 把 usb_1_dwc3 的 dr_mode 从 peripheral 改成 otg
2. 验证 /sys/.../usb@a600000/mode 可写 host
3. 接 U 盘/键鼠，enable vbus 后测 lsusb
4. 注意：dr_mode=otg 可能让 USB 串口/telnet 通道失效（WiFi 仍在，fastboot 兜底）

**当前可用镜像**
- out/boot-apps23.img：WiFi + 触摸 v3 + AW8624 + OTG 软件开关
- 回滚点 out/boot-apps17.img（无 OTG 节点，最保守）

### 2026-12-13 续：SD 卡 / U 盘 / 文件系统支持

**文件系统全部内建（rootfs 无 /lib/modules，=m 等于不可用）**
- EXFAT_FS=y、NTFS3_FS=y（同时 --disable NTFS_FS，否则 NTFS3 被依赖压成 m）
- BTRFS_FS=y、ISO9660_FS=y、UDF_FS=y、VFAT/EXT4/F2FS=y（原有）
- USB_STORAGE=y、USB_UAS=y（U 盘必需，原来是 m）

**microSD（sdhc_2）**
- DTS: vmmc=<&vreg_l9e>, vqmmc=<&vreg_l6e>, cd-gpios=<&tlmm 94>,
  bus-width=4（下游 gauguin 配置）
- 实测：mmc0: new high speed SDXC card，mmcblk0 125GiB exfat
- 挂载 /media/gauguin/B02A-D1F9，读写测试通过

**USB host（U 盘）**
- usb_1_dwc3: dr_mode=otg + usb-role-switch + role-switch-default-mode="peripheral"
- 运行时切换脚本 /usr/local/sbin/usb-host.sh on|off：
  on  = echo host > /sys/class/usb_role/a600000.usb-role-switch/role
        echo 1 > /sys/devices/platform/regulator-otg-vbus/state（5V 输出）
  off = 关 5V + 回 device 模式（串口/RNDIS 恢复）
- 实测：usb 1-1: 058f:6387 Generic Mass Storage → sdg 7.7GiB NTFS，
  读写测试通过
- 注意：ntfs3 对未正常卸载的卷会报 "volume is dirty"，用
  mount -o force 挂载再正常 umount 可清除；日常在 Windows 上安全弹出即可

**自动挂载方案（重要）**
- 系统里 udisks2 已在工作，所有可移动设备自动挂到 /media/gauguin/<UUID>
- 自写的 udev 规则（90-gauguin-automount.rules）会造成双重挂载，已停用
  （备份 /root/90-gauguin-automount.rules.disabled）
- /etc/fstab 里的固定 UUID 条目已注释（备份 /etc/fstab.bak-udev-*）
- 结论：**SD 卡换任何内核支持的文件系统都能自动挂载**，无需改配置

**当前状态**
- out/boot-apps26.img（sha256 07b2b31b…3c7e）：WiFi + 触摸v3 + AW8624 +
  OTG vbus + SD 卡 + USB host + 全文件系统
- 设备当前处于 USB host 模式（U 盘挂着）
