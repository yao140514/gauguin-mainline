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
- GitHub：账号 yao******，公开仓库，内容由我决定，稍后自动上传；上传范围计划：patches/scripts/日志/README，排除 out 镜像与 rootfs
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
- WiFi 改静态 IP 192.168.0.***（手动配置）
- 驱动优先级：AW8624 触觉（进行中）→ BQ25970 充电/OTG boost → 声音 → 移动网络 → USB host → Android USB 功能 → 通话 → 震动马达 → 传感器 → 指纹 → NFC → 摄像头（可选，模组本来半坏）

**静态 IP（已完成）**
- 探测：SSH 免密 root@192.168.0.49 可用，wlan0 = ChinaNet-Yao（DHCP）
- out/set_static_ip.sh：备份连接文件 → nmcli con mod ipv4.method manual / 192.168.0.***/24 / gw 192.168.0.1 / dns 192.168.0.1,223.5.5.5 → 后台 down/up
- 验证：192.168.0.*** 生效（manual），旧 .49 超时；已 ssh-keyscan 登记新 host key
- 后续 SSH 一律用 root@192.168.0.***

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
- 重启后 SSH 恢复，静态 IP 192.168.0.*** 持久生效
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
- wlan0 = 192.168.0.*** 正常，36s 完成启动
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

### 2026-12-13 下午：音频栈 / IPA 移动网络 / 电池 ADC

**配置修复（=m 全部不可用，rootfs 无 /lib/modules）**
- CONFIG_SOUND=m 导致 SND 最多 =m；必须 --enable SOUND --enable SND --enable SND_SOC
- SND_USB_AUDIO=y（USB 声卡即插即用）
- QCOM_IPA=y、RMNET=y（移动网络数据通路）

**IPA（移动网络）—— 打通**
- DTS 启用 &ipa（sm6350.dtsi 已有完整节点 qcom,sm6350-ipa）
- 固件：vendor 分区里叫 lagoon_ipa_fws.mdt（不是 ipa_fws.mdt），
  已提取到 patches/firmware/gauguin/ 并打进 initramfs /lib/firmware/qcom/
- DTS 加 firmware-name = "qcom/lagoon_ipa_fws.mdt"
- 实测 dmesg：
    ipa 1e40000.ipa: IPA driver setup completed successfully
    ipa 1e40000.ipa: received modem starting event
    ipa 1e40000.ipa: received modem running event
  /sys/class/net 出现 rmnet_ipa0
- 未完成：ModemManager 仍 "No modems were found"，需要 QMI 控制通道
  （主线 IPA 不向 userspace 暴露 QMI 端口，需另做 wwan/qmi 方案）

**电池（PM7250B ADC）—— 进行中**
- patch_battery_dts.py：手写 pmic@2 adc@3100 + channel@84(VBAT_SNS)
- 第一次失败：qcom,decimation=<1024> 非法（-EINVAL），主线 pm7250b.dtsi
  的 channel@84 本来就不设 decimation
- 第二次：adc 设备出现但无通道，dmesg "IRQ index 0 not found"（-ENXIO），
  adc5 probe 需要 EOC 中断
- 第三次：补 interrupts = <2 0x31 0x0 IRQ_TYPE_EDGE_RISING> + include irq.h

**音频（声音）—— 现状**
- 内核 SND/SND_SOC/SND_USB_AUDIO 已内建，但设备无 /dev/snd
- 主线 sm6350.dtsi 的 sound 节点是空的：没有 LPASS 宏、q6prm、wcd938x、
  wsa883x 节点，做外放/听筒需要 300-500 行 DTS + 平台音频驱动适配
- 短期可用：USB 声卡（host 模式 + 插声卡）、蓝牙 A2DP

**GitHub 上传状态**
- 本地仓库已 commit（42 文件，5279253），含 README/.gitignore
- 排除：out/*.img（57GB）、dl/、logs/、wayland-pkgs、*.bak、厂商固件
- GitHub 插件与 GH_TOKEN 都无法创建仓库（403 fine-grained token 无建仓权限）
- 待用户手动创建空仓库 gauguin-mainline 后推送

**新增镜像**
- out/boot-apps28.img（48.2MB，sha256 68aa7bbb…ca0d）：IPA + 音频栈 + ADC

### 2026-12-18：电池 power_supply 验证通过 + ADSP sensor PD 崩溃观察

**电池 power_supply（gauguin-battery 驱动）—— 完成**
- 新镜像 boot-apps30-battpsy.img（sha256 62f0a367…ec48）已 dd 刷入，
  内核 #93（Dec 13 10:53:23）运行中
- 之前误判"无通道"：spmi-adc5 暴露的是 in_voltage_*_input（processed, µV），不是 _raw
  实测 in_voltage_vbat_sns_input = 4332027 µV（4.33V）
- 新驱动 patches/gauguin_battery.c → /sys/class/power_supply/battery：
  capacity=34%, status=Charging, voltage_now=3715029 µV, technology=Li-ion
- DTS: ADC 增加 channel@8（ADC5_USB_IN_V_16）+ /battery 节点（io-channels vbat/usb-in）
- 关键教训：7.3.7 的 power_supply_config 没有 of_node 字段，直接删掉即可编译
- 关键教训：WSL 构建用的是 /home/yao14/gauguin/{scripts,patches} 副本，
  工作区改动必须同步过去再构建

**回归检查**
- WiFi 正常（wlan0 UP，已连 ChinaNet-Yao 5GHz）
- IPA 正常（IPA driver setup completed / received modem running event，rmnet_ipa0 存在）
- ADSP：每 ~40s 报 sensor_process USER-PD DOG 看门狗崩溃后自动恢复
  （"USER-PD DOG detects stalled initialization"），历史上每次启动都有（boot -1 共 29 次），
  非电池改动引入；WiFi 仍正常。待研究对音频(LPASS)的影响
- /dev/snd 仍无（mainline sm6350.dtsi 的 sound 节点为空）

**下一步**
- 声音：参考主线 FP4（sm7225）的 fairphone,fp4-sndcard（MM1 + USB offload）
  先让 /dev/snd 出现；内部 codec 需补 wsa/va macro + soundwire
- 移动网络：QMI 控制通道仍缺（ModemManager 找不到 modem）

### 2026-12-18 续：声音 sound 卡骨架打通（/dev/snd card0 出现）

**关键配置（原来是 =m，rootfs 无 /lib/modules 等于不可用，全部改 =y）**
- QCOM_APR、SND_SOC_QCOM、SND_SOC_QDSP6、SND_SOC_SM8250、SOUNDWIRE、SOUNDWIRE_QCOM、
  SND_SOC_USB、SND_SOC_QDSP6_USB
- 依赖项 COMMON_CLK/AUXILIARY_BUS 原本已 =y

**DTS（patches/patch_sound_dts.py v2）**
- 参考同 SoC 的 fairphone,fp4-sndcard，加 &sound：
  compatible = "xiaomi,gauguin-sndcard"（sm8250.c 机器驱动注册，.data = "sm7225"）
  model = "Xiaomi Redmi Note 9 Pro 5G"
  mm1-dai-link（q6asmdai MSM_FRONTEND_DAI_MULTIMEDIA1）
  usb-dai-link（q6usbdai USB_RX + q6afedai USB_RX + q6routing）
- 坑 1：主线 sm6350.dtsi 的 q6asmdai 没有子节点 → "No dais found in DT" (-22)
  v2 补 dai@0/1/2（MM1-MM3）

**实测（boot-apps32-sound2.img, sha256 bb266cab…f722）**
- /proc/asound/cards: 0 [X5G] sm7225 - Xiaomi Redmi Note 9 Pro 5G
- /dev/snd: controlC0 pcmC0D0c pcmC0D0p timer
- qcom,apr 探测成功：aprsvc:service:4:3/4/7/8（q6core/q6afe/q6asm/q6adm）
- "MultiMedia1: ASoC: no backend DAIs enabled" 属正常：还没有后端 codec/路由

**遗留问题：ADSP 每 ~40s sensor_process 看门狗崩溃（历史所有启动都有）**
- 崩溃后 ADSP 自动恢复，声卡 card0 仍保持注册（input: USB Offload Jack 重新探测）
- 但播放会被每 40s 的 ADSP 重启打断 → 内部音频需要先解决或容忍
- 搜索结论：属主线 qcom 已知通病（pyxis wiki 同样报错）

**音频下一步（内部 codec）**
- 下游 gauguin 音频：bolero 3 宏（va/rx/tx）+ swr1/swr2 + wcd9375 codec + wsa883x
- 主线缺 sm6350 的 soundwire 控制器/宏节点与配套 compatible → 需大改 DTS + 适配
- 短期可用：USB 声卡（host 模式，SND_USB_AUDIO 已内建）、蓝牙 A2DP（hci0 已 UP）

### 2026-12-18 续：移动网络 —— QRTR 打通、ModemManager 识别到 modem、UIM 会话修复

**重大进展**
- ModemManager 通过 QRTR (qcom-soc 插件) 发现 modem：
  mmcli -L → /org/freedesktop/ModemManager1/Modem/0 [QUALCOMM INCORPORATED]
  ports: qrtr0 (qmi), rmnet_ipa0 (net)
- qrtr-lookup 能看到全部 QMI 服务（DMS/UIM/WDS/NAS/WMS 等 28+ 个）

**卡住的问题 1：GW primary session index unknown → sim-missing（已解决）**
- 主线 Linux 没有 Android RIL 去激活 USIM 的 "primary GW provisioning session"
- 修复：安装 /usr/local/sbin/gauguin-modem-uim.sh + 开机服务 gauguin-modem-uim.service
  （Before=ModemManager.service；等 DMS → sim power on → 抓 USIM AID → change-provisioning-session）
  做法参考 postmarketOS msm-modem-uim-selection（via danieljohnmorris/omarchy-phone）
- 实测：服务 active，日志 "Successfully changed provisioning session"，
  卡状态 Primary GW: slot '1', application '2'
- 另发现：card status 的 AID 在 "Application ID:" 的下一行（awk 需取下一行）

**卡住的问题 2：modem 拒绝切 online（未解决）**
- dms-get-operating-mode → Mode: 'offline'
- dms-set-operating-mode=online → QMI protocol error (52) 'DeviceNotReady'
- 已尝试（均无效）：
  - 激活 UIM 会话 + 重启 MM（MM 状态 unknown→disabled→enabling→DeviceNotReady 回 disabled）
  - sim-power-on=1（返回 NoEffect，但让 USIM app 从 detected → ready、PIN1 not-initialized → disabled）
  - uim-switch-slot=1（NoEffect，slot1 本来就 active、ICCID 可读）
  - ip link set rmnet_ipa0 up
  - dms reset（成功但模式仍 offline）、low-power/factory-test（InvalidTransition）
  - 干净重启（开机服务先建会话，MM 后启用）→ 仍 DeviceNotReady
- 线索：dms-get-capabilities 的 Networks 为空、Max TX/RX 0、model '0'（IMEI/MEID/固件版本正常）
- rmtfs 正常：打开 /dev/sdf2(modemst1) /dev/sdf3(modemst2)，无 failed 日志
- 怀疑方向：modem NV/校准数据不全、或 sm7225 modem 固件与主线配合缺少某种初始化

**声音（内部 codec）本轮未动**
- 上轮已完成：/dev/snd card0 (X5G) 出现，MM1+USB offload 骨架
- 内部 codec 需要补 WCD9375 + bolero(va/rx/tx 宏) + soundwire（下游 gauguin-audio-overlay.dtsi 可参考）

### 2026-12-18 续2：DeviceNotReady 排查（未解）+ 状态确认

- modemst1/modemst2 各 8MB，头部有 "IMGEFS1/2" 签名，非空 → NV/EFS 数据在
- rmtfs 正常打开 /dev/sdf2/sdf3；IMEI/MEID/固件版本查询正常
- ModemManager：收到 simple connect 后卡在 enabling（等 dms set operating mode=online），
  该调用稳定返回 QMI error 52 'DeviceNotReady'
- 结论：modem 侧拒绝 online，根因未定位（怀疑固件初始化或主线缺少某步 modem 配置）
- 当前状态：声卡 card0 在、WiFi 正常、ADSP 仍在 40s 崩溃循环、gauguin-modem-uim.service 已启用

### 2026-12-18 续3：modem 配置排查 + 内部音频可行性分析

**modem**
- 主线 IPA 的 QMI 握手（ipa_qmi.c）正常：modem_ready/uc_ready 均满足（否则不会注册 rmnet_ipa0）
- NAS get-system-selection-preference 返回完整健康配置（gsm/umts/lte/5gnr + 全部频段 + cs-ps），
  说明 modem NV/配置没问题；DeviceNotReady 仍原因不明（固件/初始化序列问题）
- 设置 NAS 偏好返回 DeviceUnsupported（不影响结论）

**内部音频 —— 可行性确认（尚未动手写 DTS）**
- 下游 lagoon/gauguin 音频硬件地址与主线 sm8250 LPASS 完全一致：
  rx_macro@3200000, tx_macro@3220000, wsa_macro@3240000, swr1@3210000(rx), swr2@3230000(tx)
- 下游 SWR 中断：swr1(GIC_SPI 297)、swr2(GIC_SPI 296 + pdc 144)
- 下游 gauguin 用 wcd937x codec（SoundWire）+ va/rx/tx 三宏；wsa 宏 disabled
- 主线已有驱动：lpass-{va,rx,tx}-macro、wcd937x/sdw、qcom,soundwire-v1.5.1（需配好节点）
  sm6350.dtsi 已有 lpass_tlmm(pinctrl) 与 q6afeclk (q6afecc)
- 主线范例：qcm6490-idp.dts（但用新 audioreach q6apm 栈）；我们的 sm7225 用老 q6asm/q6afe 栈
- 待做：写 patch_sound_codec_dts.py（pinctrl 状态 + 3 宏 + swr1/2 + wcd937x codec + DAI links）
  并启用 CONFIG_SND_SOC_WCD937X_SDW / LPASS_*_MACRO 等内建

### 2026-12-18 续4：内部音频 codec 首次接通 → 触发黑屏重启 → 已回滚

**内部音频进展（boot-apps33/34）**
- 新增 patch_sound_codec_dts.py (v3) + patch_sound_codec_fix.py (v4)：
  pinctrl(rx/tx swr) + va/rx/tx macro + swr1/swr2 + wcd9375 codec + WCD Playback/Capture DAI links
- 配置：SND_SOC_WCD937X_SDW / LPASS_VA/RX/TX_MACRO / PINCTRL_LPASS_LPI / PINCTRL_SM6350_LPASS_LPI 全部 =y
- apps34 实测探测成功：
  - rx_macro/tx_macro 探测（rx_macro 有 "Unsorted reg_defaults" 警告）
  - swr1/swr2 qcom-soundwire 探测（din/dout ports mismatch 警告，非致命）
  - wcd937x codec bound 两个 sdw 从设备 (sdw:2:0:...:4 / sdw:3:0:...:3)
  - "Headset Jack" input 出现，声卡 card0 正常注册
- 但：**apps34 开机约 60 秒黑屏重启，循环**（用户反馈"隔一段时间自动重启，直接黑屏重启"）
  - 时间线：boot 20:44:32→20:45:21、20:45:21→20:45:21、20:46:25→20:46:39（均 <60s）
  - 疑似音频栈 + ADSP 每 40s 崩溃恢复叠加导致 kernel crash/panic
  - apps33 时 pinctrl 未内建（rx/tx macro 未 probe）→ 没触发

**已回滚**
- dd 刷回 /root/boot-apps32-sound2.img（sha bb266cab…f722），20:47:20 启动后稳定 >3 分钟
- 设备当前：apps32（声卡 card0 在，无 codec），WiFi 正常，ADSP 仍每 40s 崩溃
- 回滚前备份：/root/boot-sde55-backup-1218-2046.img（= apps34 有问题的 codec 镜像）

**待办 / 下一步**
- 找 codec 镜像崩溃根因：下次刷 apps34 时看 /sys/fs/pstore（ramoops@ffc00000 有保留内存）
  或开 pstore/console 输出抓 panic；重点怀疑 ADSP crash 时 apr/ASoC 卸载路径
- 设备是 Ubuntu 24.04 rootfs（systemd 255.4），WiFi 连上但 ping 223.5.5.5 失败（无外网？）
- 用户反馈：黑屏自动重启循环（已通过回滚解决）

### 2026-12-18 续5：codec 镜像重启循环诊断（pstore/实时 dmesg 落盘）→ 再次回滚

**新镜像 boot-apps35-pstore.img（sha 96716dd7…bf1e）**
- 开启 CONFIG_PSTORE_RAM=y / CONFIG_PSTORE_CONSOLE=y（ramoops@ffc00000 已有保留内存）
- 仍保留 codec v4 DTS + LPASS pinctrl 等全部音频改动 → 同样 40s 左右黑屏重启循环

**诊断结果**
- pstore: ramoops 注册成功（"printk: legacy console [ramoops-1] enabled"、"pstore: Registered ramoops"），
  但重启后 /sys/fs/pstore 为空；启动时大量 "ramoops: uncorrectable error in header" → 没抓到 panic
- 用 dmesg -w 实时落盘 + 每 2s sync，抓到崩溃前最后日志：
  最后一条 [43.199910] novatek health；之后没有任何内核输出就硬复位
- 关键：ADSP 启动于 9.33s，按 apps32 的规律 ADSP crash 应在 ~49.3s；而复位在 ~43-45s（更早），
  且实时日志里连长 "fatal error received" 都没有 → 本次复位不是 ADSP crash 直接导致
  （之前假设的"音频栈 + ADSP 崩溃恢复叠加"不成立）
- 对比：apps32（无 codec）稳定；apps33（pinctrl 未生效，macros/swr/wcd 都没绑定）稳定；
  apps34/35（va/rx/tx 宏 + swr1/2 + wcd937x 绑定 + WCD 链路）→ 约 43s 硬复位
- 尝试：SSH 上去第一时刻 SIGSTOP pipewire/wireplumber（测试是否用户态音频探测触发），
  但 ssh 受 WiFi 启动时序限制（约 21s 后才可用），实验未完成（连接被复位打断）

**已回滚**
- 回滚到 /root/boot-apps32-sound2.img（sha bb266cab…f722），21:07:15 启动，21:08:55 已稳定运行 >1.5 分钟
- 当前设备：apps32（声卡 card0 在、无 codec、WiFi 正常），
  回滚前 boot 备份 /root/boot-sde55-backup-1218-2106.img（apps35 pstore 镜像）

**下一步排查思路（下次）**
- 二分法：只带 macros / 只带 swr+wcd 等逐步缩小范围
- 或在 21s SSH 前用 /etc/systemd 预置的 early 脚本（放个 oneshot 服务）来提前 SIGSTOP/停掉 pipewire、或提前打标记
- 留意 ~43s 硬复位与 SoundWire/WCD/宏 的某个延时工作（runtime pm / MBHC 等）关系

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


### 2026-12-18 续8：variant B（macros+swr）测试完成 → 硬复位与 wcd937x 相关、高负载与宏相关 → 用户要求回退并成功恢复 apps32

**variant B 上传与刷写（boot-apps37-swr.img，sha 1dda131c…e166）**
- WSL scp 上传（设备空闲时成功，50MB），sha256 校验一致
- 21:52:52 dd 刷入 + reboot（先备份 boot → /root/boot-sde55-backup-1218-2152.img）

**测试结果（关键二分结论）**
- 观察 130s：uptime 连续增长 22.9 → 95.6s（跨过 43s 点，**不再硬复位**）✓
- 但 load 持续上升：0.86 → 1.59 → 4.32 → 8.55（uptime 95s），之后串口读到 **18.29** 且 ssh 命令执行极慢（`date` 都回不来）、串口 shell 的 ps 卡死
- 高负载症状与 apps36（macros_only）一致
- 结论：
  - **~43s 黑屏硬复位 ↔ wcd937x（codec/链路）相关**（variant B 去掉了 wcd937x 就不复位）
  - **高负载 ↔ macros/swr 相关**（apps36 和 apps37 都有；具体是 3 宏还是 swr 未进一步细分）
- 当时未等到诊断输出就高负载卡住；诊断脚本 bisect_swr_diag.sh 超时

**回退过程**
- 用户指令："回退稳定版继续"
- 22:00:16 尝试 ssh 直接 flash → 高负载下 ssh 连上也要几分钟无回显，失败；停掉
- 请用户长按电源键强制重启
- 22:04:45 用户重启后早期窗口脚本 rollback_early_window.sh 捕捉到 ssh（1s 轮询 ConnectTimeout=2）：
  - 备份 boot → /root/boot-sde55-backup-1218-2203.img（sha 2792b5e8…）
  - 写入 /root/boot-apps32-sound2.img，回读校验 sha256 = bb266cab…f722 ✓
  - 22:04:47 FLASH_OK 发出 reboot
- 22:03:27 验证（uptime 0 min，load 0.52，card0 [X5G] 在，无 pipewire mask 残留）✓

**本轮新增脚本（工作区 out/）**
- bisect_swr_step1.sh / bisect_swr_upload.sh / bisect_swr_flash.sh / bisect_swr_watch.sh / bisect_swr_diag.sh
- ssh_probe_verbose.sh / rollback_apps32_now.sh / rollback_apps32_bg.sh / rollback_early_window.sh / verify_apps32.sh
- 注意：重启后早期窗口只有几十秒～~2 分钟（load 上升前），必须用 1s 轮询的 ssh 捕捉脚本立即刷写

**当前状态**
- 设备 = apps32（sha bb266cab…f722）稳定，load 正常，声卡 X5G 在，无 mask 残留
- 音频待办：细分高负载元凶（macros 还是 swr；可试 swr_only 或单宏），查 q6afe Unknown cmd 0x100f6 / clock 等线索
- 移动网络 DeviceNotReady 未解；之后 routing mixer (amixer/UCM) 才能出声


### 2026-12-18 续9：移动网络打通！根因=缺 modem_pr（MCFG 配置）→ DeviceNotReady；补上后 5G/LTE 数据正常

**用户指令**："行，先做移动网络、USB host、通话"；此轮专注移动网络并完成。

**排查过程（apps32 稳定版上）**
- ModemManager 仍 enabling→DeviceNotReady；qmicli 确认：
  - dms-get-operating-mode: offline
  - dms-get-capabilities: Networks ''、Max TX/RX 0；dms-get-model '0'；dms-get-band-capabilities: **Bands 'none', LTE bands 'none'**
  - dms-get-activation-state: not-activated（CDMA 概念，无关）；user-lock NotSupported
- UIM：usim app ready、PIN1 disabled、provisioning session slot1 app2 正常（开机服务成功）
- rmtfs/tqftpserv/pd-mapper 都正常（ADSP sensor PD 每 40s crash 是固件内部问题，与 modem 无关）
- 无效尝试：uim-reset、unbind/bind modem（bind 后 state=offline，echo start 导致整机意外重启一次）
- **根因发现**：dms band-capabilities 全 none → modem 没有任何频段/网络能力 → 拒绝 online（DeviceNotReady）
  → 对比原厂 modem 分区（/dev/sde48，FAT16 4K 扇区，Linux 挂载不了；dump 到 WSL /home/yao14/gauguin/modem_part.img 用 python 解析）
  → 分区 image/ 下有 **modem_pr/**（mcfg 配置 14MB + so 6MB，共 258 文件 20MB）
  → 我们此前只提取了 modem.mdt + modem.b*，**没放 modem_pr**；tqftpserv 日志也报 modem_pr/... 缺失（"可选"判断错误）
  → tqftpserv translate.c 确认：请求 /readonly/firmware/modem_pr/... 映射到 /lib/firmware/qcom/modem_pr/...

**修复**
- 从 modem_part.img 用 python FAT16 解析提取 image/modem_pr → /home/yao14/gauguin/modem_pr_dump
- tar czf 上传设备解压到 /lib/firmware/qcom/modem_pr（chown root:root，20M/258 文件）
- 备份 tar 存工作区 out/modem_pr.tar.gz（2.4MB）
- **reboot 设备**（让 modem 启动时通过 tqftpserv 加载 MCFG）

**修复后实测（重启后自动全流程，无需手动干预）**
- tqftpserv 日志大量 modem_pr/mcfg/configs/... 读取请求（含 mcfg_hw/mbn_hw.dig、oem_hw.txt、Bitra/...LA/DSDS_CDMALess/mcfg_hw.mbn 成功）
- dms-get-band-capabilities: GSM/WCDMA 全频段 + LTE 1,3,5,7,8,34,38,39,40,41 + NR5G 1,3,41,78,79
- dms-get-capabilities: Networks 'cdma20001x, evdo, gsm, umts, lte, 5gnr'，Max TX 1800000 / RX 3100000
- dms-set-operating-mode=online → Successfully；Mode online
- **ModemManager 开机自动**：unknown→disabled→enabling→enabled→registered→connecting→**connected**
  - simple connect 10/10 all done；bearer1 IPv4 10.210.135.152/28 + IPv6 240e:469:250:f54f:... DNS/MTU 1410
  - 接口：qmapmux0.0@rmnet_ipa0
- mmcli -m 0：state connected、access tech lte、signal 54%、operator 46011 CHN-CT、registration home、packet service attached
- 绑定 qmapmux0.0 连通性测试（test_mobile.py）：TCP 223.5.5.5:53 CONNECTED；UDP DNS 收到 61 字节响应 ✓
- 注：访问 NAS serving-system 曾显示 registered / 5gnr（5G 注册，数据承载 LTE 也可）

**本轮新增脚本（工作区 out/）**
- modem_status_check / modem_uim_probe / modem_dms_try / modem_deep_probe / modem_fw_check / pd_mapper_check / pd_check2
- modem_start_inspect / clone_pd_mapper / pd_mapper_src_check / pd_mapper_kernel_check / pd_mapper_src2
- pd_debug_probe / qmicli_uim_help / qmicli_dms_help / modem_restart_test_device+run / modem_stop_probe
- modem_unbind_test_device+run / check_after_reboot / uim_reset_test / dms_state_reads / modem_partition_check
- modem_part_list / dump_modem_part / fat16_list.py / fat16_extract_modem_pr.py / modem_pr_inspect / tqftpserv_translate_view*
- tqftpserv_main_view / upload_modem_pr / reboot_with_modem_pr / check_modem_pr_effect / modem_online_check
- mm_diag_restart / modem_data_check / mm_state_now / test_mobile.py / run_mobile_test.sh

**注意点（持久化）**
- modem_pr 已写入设备 rootfs /lib/firmware/qcom/modem_pr（持久）。以后重建 rootfs 镜像时需包含它（源：/home/yao14/gauguin/modem_pr_dump 或 out/modem_pr.tar.gz）
- 设备此前多次重启后现在 modem 自动 online + MM 自动 connected（UIM 服务开机先建 provisioning session）
- 之前"重启 modem"实验（unbind/bind+echo start）导致系统意外重启——以后不要轻易 unbind modem

**移动网络完成；下一步：USB host、通话**


### 2026-12-18 续10：USB host 验证通过；"通话"探索——ModemManager 语音接口可用但 QMI dial 被拒（InvalidArgument），系 VoLTE/IMS 缺位

**USB host**
- 当前设备默认 device 模式（role=device，otg-vbus disabled，gadget 串口/RNDIS 活跃）
- 执行 `/usr/local/sbin/usb-host.sh on` 成功：
  - role=host，otg vbus=state enabled（5V 输出）
  - dmesg：xhci-hcd.0.0auto 注册（usb1/usb2，xHCI 1.10，Host supports USB 3.0 SuperSpeed）
  - /sys/bus/usb/devices 只有 root hub（1-0:1.0, 2-0:1.0）→ 目前没插外设
  - 注意：host 模式下 USB gadget（ttyGS0 串口/usb0/usb1 RNDIS）不可用；`usb-host.sh off` 切回 device
  - 待用户插入 U 盘/键鼠验证枚举

**通话探索（"通话"任务）**
- ModemManager 1.23.4 暴露 Voice 接口（org.freedesktop.ModemManager1.Modem.Voice）；mmcli --voice-* / --help-call 可用
- `mmcli -m 0 --voice-status`：emergency only: no
- 创建并拨号：
  - `mmcli -m 0 --voice-create-call="number=10000"` → Call/0 outgoing (unknown) ✓
  - `mmcli --call 0 --start` → MM 调 QMI VOICE Dial Call（0x0020，仅 Calling Number TLV 0x01；libqmi 里 Dial Call 的 input 也只有这一个 TLV）
  - → **QMI protocol error (48): 'InvalidArgument'** → call terminated
- `qmicli --voice-get-config`：Current Voice Domain Preference: **ps-preferred**（VoLTE/IMS 优先）
- 分析：
  - 中国电信 CHN-CT (46011) 已无 2G/3G CS 网络（CDMA 退网，VoLTE-only 网络）
  - voice domain 是 ps-preferred，且 IMS 未注册（主线没有 IMS/VoLTE 管理），CS 域又没有可回落网络 → modem 拒绝 dial：InvalidArgument
  - modem 固件里有 IMS 服务：`77 IMS QMI Priv service`、`33 IMS application service`(port 92)、`18 IMS settings service`(port 94)；
  - ModemManager 1.23.4 不管理 IMS/VoLTE；libqmi 也没有 IMSA/IMSS 接口（无工具可调）
  - MM 源码分析（下载 Debian sources 1.24.2 mm-call-qmi.c / qmi-service-voice.json 确认）：
    - call_start 只设置 calling number
    - "Voice Config" 消息 input 有 Voice Domain Preference TLV 0x18（可设），但 qmicli 未暴露 set（--help-voice 只有 get-config/noop）
- **短信 SMS**：
  - mmcli --messaging-create-sms 成功创建 SMS/0（+8619918863505 "Hello gauguin mainline"）
  - `mmcli -s 0 --send` → mmcli 报"已到超时限制"；MM 日志无报错、SMS 状态 unknown
  - messaging-status: supported storages sm/me，default me
  - 推测也与 IMS/电信 SMS 相关，未深究

**新增脚本（工作区 out/）**：usb_host_check / usb_host_on_test / voice_sms_check / voice_help / voice_create_test / voice_start_test / fetch_mm_qmi_voice_src / qmicli_voice_check / qmicli_help_voice / voice_get_config / fetch_mm_src2 / check_dl_content / fetch_mm_debian* / grep_mm_voice / fetch_mm_call_qmi / view_call_qmi_ctx / fetch_libqmi_voice / libqmi_dir_list / libqmi_src_list* / libqmi_glib_list / fetch_voice_json / view_voice_json_dial / voice_json_ctx / sms_create_test / sms_test_device+run / sms_send_test / sms_status_diag

**当前设备状态**：apps32 稳定 + modem 已 online/connected（qmapmux0.0）+ USB 切到了 host 模式（vbus enabled）

**通话下一步选项**
- A) VoLTE/IMS 逆向（大工程：QMI IMSA/IMSS + IMS APN bearer，主线生态无现成方案）
- B) 换有 2G/3G 的卡（中国移动/联通）测 CS 呼叫（MM CS dial 路径）
- C) 网络电话（VoIP/SIP/微信等）走移动数据
- 或先回原优先级：Android USB 功能 → 震动/传感器/指纹等


### 2026-12-19 开机恢复；GPU 实测（freedreno/glmark2 正常）；音量键适配开工

**用户**："已开机"（此前设备离线；另上轮问：USB 设置里控制？GPU 为何像 CPU 渲染？已先文字答复）

**开机状态**
- uptime 0 min、load 0.70；USB role=device（重启默认）、otg-vbus disabled；声卡 X5G 在；WiFi 192.168.0.*** 恢复；modem 自动上线正常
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


### 2026-12-19 续：音量键验证通过；开机网络时序分析（回答"WiFi/移动数据为何要等几秒"）

**音量键验证 ✓**
- 用户确认"音量键正常"；volkey_test.log 事件：
  - 07:58:15-16 gpio-keys(VolumeUp) code=115 value 1/0
  - 07:58:17-18 pm8941_resin(VolumeDown) code=114 value 1/0
- 新内核 boot-apps38-volume.img（sha 72b83cf3…f430e）已刷入，重启后正常

**开机时序（本次 07:56:35 起）**
- systemd-analyze：kernel 6.274s + userspace 8.273s = 14.548s（graphical.target 8.214s）
- blame：gauguin-modem-uim 3.865s、modem-start 1.792s、NetworkManager 1.785s、phosh 1.043s
- 07:56:35 rmtfs/tqftpserv/modem-start/NM/wpa_supplicant 启动；modem-start 完成（dmesg 8.65s modem powering up → 9.76s modem up）
- 07:56:37→41 gauguin-modem-uim.service（3.865s：等 DMS→sim-power-on→读 USIM AID→change-provisioning-session）
- 07:56:41 ModemManager 启动；07:56:45 created modem0（qcom-soc）
- 07:56:48 wlan0 associated（dmesg 21.1s）+ DHCP + NM activated → **WiFi 可用**
- 07:56:51 gsm_def_char assertion；07:57:01 SUPL server timeout（~10s）；**07:58:11 assistance data types timeout（~70s）**
- 07:58:11 state unknown→disabled→enabling→registered；07:58:14 connecting；07:58:15 connected（qmapmux0.0，IPv4 10.120.10.40/28 + IPv6 + DNS）
- 07:58:18 MM：network reject indication cs-domain-not-available（呼应通话 CS 失败）

**结论（回答用户）**
- WiFi 需：rmtfs/tqftpserv → modem-start 启 ADSP/modem（wlan PD）→ tqftpserv 供 wlanmdsp.mbn → ath10k 固件（dmesg 15.5s）→ wlan0 关联（21.1s）→ DHCP
- 移动数据更慢：① UIM provisioning 3.9s（Before=ModemManager）；② MM 初始化 modem 时等 QMI 指示超时（SUPL 10s + assistance data 70s 这次；12-18 那次 10+22s）→ 再 enable/注册/连接 4s；本次 WiFi 07:56:48 → 数据 07:58:15（慢 87s）
- 优化可能：MM assistance data 等待无配置开关（需改 MM/升级）；uim 脚本轮询可优化；modem-start 正常

**本轮脚本**：boot_timing_check / boot_timing2 / boot_mm_timeline / mm_loc_help / volkey_listen.py / run_volkey_listen / deploy_volkeys / verify_volkeys / check_build_volkeys

**下一步**：按规划做"传感器"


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


### 2026-12-19 续5：声音 —— 现代环境重测 codec：v4 稳定不再复位/高负载；播放通路已打通到 DAPM/codec，DSP 不发 WRITE_DONE（待修 wcd937x DAPM 连接）

**关键发现：之前 codec 的 43s 硬复位/高负载是"ADSP 每 40s 崩溃"旧环境造成**
- 传感器修复后 ADSP 稳定（crash=0），重测 variant-b（apps40，va/rx/tx 宏 + swr，无 wcd）：load 0.5 正常（此前 18-31）→ 高负载根因=ADSP 崩溃重启叠加
- full v4（apps41-audio-v4.img，sha256 `fd25cadd1a092e88d829115e79b3128854bd58b5fa9f5aceb3b297a4b9ae7aa9`，DTS=当前 stable + codec v3+v4 full）：
  uptime 连续 >3min（跨过 43s），load 0.15，无硬复位 → 之前硬复位同样来自 ADSP 崩溃环境
- 加了自动回滚保险：/root/audio_guard.sh + audio-guard.service（.audio_guard/.audio_boots 计数≥2 则 dd 回 stable boot-apps39-fastrpc.img）；v4 稳定后已写 .audio_alive、删 .audio_guard、disable 服务
- 之前构建/部署用的脚本：out/make_variant_b2.py、audio_prep_varb.sh、audio_prep_v4.sh、build_audio_varb.sh、deploy_audio_varb.sh、deploy_audio_v4.sh、watch_audio_v4.sh、audio_v4_alive.sh
- 设备上 audiodiag.service 仍在（/root/audiodiag.py 记录 load/irq/sysrq，270s 后自退；可后续禁用）

**v4 音频栈现状（声卡 card0 X5G）**
- dmesg：rx_macro/tx_macro/va_macro 探测；swr1/swr2 qcom-soundwire 探测（"din-ports mismatch" 警告，非致命）；`wcd937x_codec audio-codec-0: bound sdw:2:0:0217:010a:00:4 / sdw:3:0:0217:010a:00:3`；Headset Jack、USB Offload Jack input 出现
- 声卡：pcmC0D0p/c (MultiMedia1)，DPCM 结构由 qcom_snd_parse_of 自动判定（无 codec 子节点=FE dynamic；带 codec+platform=BE no_pcm），FE=MM1，BE=WCD Playback/WCD Capture/USB
- mixer 路由（手动）：`RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1`=on；`RDAC3_MUX`=RX1；`EAR_RDAC Switch`=on
- 播放时 DAPM：EAR、EAR PGA、EAR_RDAC、RDAC3、RDAC3_MUX、RX1、IN1_HPHL、CLS_H_PORT 全 On（听筒路径已上电）；
  **"WCD AIF Playback" widget = Off in 0 out 0**（未与 RX1 连接）

**播放卡点定位（kprobe/ftrace，不改内核）**
- 短 1s wav + 大 buffer 可 rc=0（写满即返回）；长 wav（6s /tmp/long.wav）aplay EIO
- EIO 来源：ALSA wait_for_avail 超时（wait_time = buffer_size*1100/rate ms；pcm_lib.c:2027）
- kprobe trace（uptime 秒）：
  - 69.666 trigger START(cmd=1) → hwp(q6asm_get_hw_pointer) ret=0
  - 70.468 trigger STOP(cmd=0)（aplay 已失败 0.8s）→ 70.475 起 kworker 一次性调用 8× snd_pcm_period_elapsed
  - 说明：播放期间 DSP 不回 WRITE_DONE，直到 STOP 后才 flush 出 8 个 elapsed（此时已非 RUNNING，不更新 hw_ptr）
- 其他 kprobe：q6routing_stream_open ret=0；q6adm_matrix_map ret=249（正数=wait_event_timeout 剩余 jiffies=成功）；q6asm_write_async ×4 ret=0；q6asm_run_nowait ret=0
- BE 侧：q6afe_dai_prepare / q6afe_cdc_dma_port_prepare / q6afe_port_start 都在播放开始调用；q6afe_dai_shutdown 0.83s 后（aplay 失败）
- hw buffer 上限小：aplay --buffer-time=2700000 实际 buffer_size=34560 frames、period 4320（0.72s）；--buffer-size=524288 被拒（set_params 失败）；wait 时间不够长（720ms*1.1=792ms vs DSP 延迟~810ms）
- wcd937x 驱动差异：wcd937x.c 的 wcd937x_audio_map **没有 AIF/Playback → RX1/RX2/RX3 的 DAPM route**，也没有 wcd938x.c 的 `SND_SOC_DAPM_SUPPLY("RXCLK", ..., wcd938x_codec_enable_rxclk)` + `{"RX1", NULL, "RXCLK"}`/RX2/RX3 路由；疑似上游 wcd937x playback 支持缺失/不完整
- 参考 wcd938x.c 行：2842 RXCLK supply、2930/2940/2949 RXn→RXCLK route；3303 stream_name "WCD AIF1 Playback"（wcd937x 为 "WCD AIF Playback"，2731）

**下一步（声音续）**
1. 给 wcd937x.c 补 DAPM：仿 wcd938x 加 RXCLK supply（含 enable_rxclk 事件，读 wcd937x 寄存器实现）或最小化先加 {"RX1", NULL, "WCD AIF Playback"} 等 route 试验；重编内核（build_audio_varb.sh 流程，当前树 DTS 已是 v4 full）
2. 再测 aplay 长音频（听筒）；测 capture（wav 录音）
3. 配 UCM / PipeWire 默认参数（buffer/period）
4. 之后：通话/指纹/NFC/摄像头/剩余硬件/优化/发布 github/UEFI/Android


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


### 2026-12-19 续6：声音 —— 发现 mixer 路由缺失并补齐（aplay 恢复正常）但仍无声；设备 RCU stall 卡死已串口救回

**补齐 mixer 路由（关键发现）**
- 之前只设了 RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1 / RDAC3_MUX / EAR_RDAC Switch，漏了 RX macro 与 WCD937x 两级控件：
  - RX macro 全部默认 ZERO：RX_MACRO RX0 MUX、RX INT0_1 MIX1 INP0、RX INT0 DEM MUX、RX_EAR Mode Switch
  - WCD937x 的 SWR 端口开关默认 off：HPHL Switch / HPHR Switch / CLSH PA Switch
- 参照 vendor /etc/mixer_paths_lagoonqrd.xml 的 handset 路径（已 dump 到 WSL /home/yao14/gauguin/tmp/mixer_paths_lagoonqrd.xml）设置为：
  RX_MACRO RX0 MUX=AIF1_PB；RX INT0_1 MIX1 INP0=RX0；RX INT0 DEM MUX=CLSH_DSM_OUT；RX_EAR Mode Switch=1；
  HPHL Switch=1；RDAC3_MUX=RX1；EAR_RDAC Switch=1；RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1=1
- 全设后播放 6s 440Hz wav：`aplay -D hw:0,0 /tmp/long.wav` **rc=0，无 EIO**；/proc/asound/card0/pcm0p/sub0/status 每秒 hw_ptr/appl_ptr 正常推进（不再出现 STOP 后才 flush WRITE_DONE）→ DSP→AFE→SWR→WCD937x 数据通路已打通
- 但用户确认**仍无声音**

**仍无声的深度诊断**
- 播放中 DAPM：codec-0：RX1/RDAC3_MUX/RDAC3/EAR_RDAC/EAR PGA/EAR/IN1_HPHL 全 On；WCD AIF Playback 显示 Off in 1 out 0（仅表示无同类 widget 连接，不影响）
- rxmacro：RX AIF1 PB/RX_MACRO RX0 MUX/RX_RX0/RX INT0_1 MIX1 INP0/RX INT0_1 MIX1/RX INT0 DEM MUX/RX INT0_1 INTERP/RX_MCLK/HPHL_OUT 全 On
- kprobe：sdw_stream_add_slave ports=1 ret=0；sdw_stream_add_master ports=1；sdw_enable_stream ret=0；qcom_swrm_port_enable 有调用
- SWR master 寄存器 0x000=0x1050001、0x004=0x03、0x014=0x01；slave(2-0/4) SCP/DP 区基本为 0，DP1 区 0x103=1（待细看）；codec csr 寄存器（regmap sdw:3:0:...-wcd937x_csr）已读取：3008=c1、300a=80、3408=03、3409=09、340d/e/f=bc、344e=04 等
- 设了 vendor handset 路径 + EAR_PA Volume=0、RX_RX0 Digital Volume=84、RX_RX0 Mix Digital Volume=84、HPHL/HPHR Volume=20 后播放 8s 仍无声
- 准备继续查：master SWRM 端口控制寄存器 0x1124/0x1164 等 + channel enable，以及 rxmacro 数字增益、codec RX1/EAR 增益链

**设备卡死 + 串口抢救**
- 用户反馈"卡死了"：ping 192.168.0.*** 100% 丢包、SSH 超时；但串口 COM25 root shell 可用
- 串口看到：load 4.18，kworker/u32:2+events_unbound 与 kworker/u32:5+events_unbound 处于 D 状态；dmesg `rcu: INFO: rcu_preempt detected stalls on CPUs/tasks:` @1466s、@1530s，NMI backtrace cpu2（dbus-daemon 用户态）
- 与 08:30 传感器阶段那次 RCU stall 同类（偶发，尚不能确定与音频测试循环播放有关）；上次是 UFS 控制器超时，这次 tail 未见 ufshcd 错误
- 处理：串口执行 `reboot -f` → 约 20s 后 SSH 回来（09:39:36 up 0 min，load 0.96，声卡在，无 aplay 残留）
- 教训：以后播放测试别用无限循环，小步短时；设备卡死先 ping，再串口 COM25 reboot -f
- 新增脚本：out/audio_diag_s1~s5.sh、audio_kprobe_s1~s3.sh、audio_test_ear_s1~s3.sh、audio_regs_s1~s2.sh、audio_diag_s6.sh、wait_ssh_back.sh、post_reboot_check.sh

### 2026-12-19 续7：声音根因找到并修复 —— wcd937x-sdw.c probe 数组越界把 HPH_L 的 ch_mask 覆盖成 8（→ SWR 通道错位/无声）

**根因定位链（重启后新内核前）**
- 重启后（09:39 起来）重设完整 earpiece mixer + 播 3s：aplay 正常播完、hw_ptr 正常，但仍无声
- 抓 SWR 寄存器：master 0x1124(port1 bank0)=0x08000003 → EN_CHAN=0x08；slave DP1 CHANNELEN(0x120)=0x08（播放时）→ 通道是 bit3 而不是 bit0
- kprobe sdw_write_no_pm：enable 时写 slave 0x120=0x8（应为 0x1）；sdw_stream_add_slave 入参 pnum=1 cmask=8
- kprobe wcd937x_sdw_hw_params（嵌套解引用 `+4(+80($arg1))`）：入口时 wcd->port_config[0].ch_mask=8；运行时 ch_info[0]={port=1, ch_mask=8, master_ch_mask=1}（ch_info[1] 正常=2/2）；而 wcd937x-sdw.o .data 静态初值 rx_ch_info[0].ch_mask=1
- 结论：wcd937x-sdw.c wcd9370_probe 中 `for (i=0;i<master_ch_mask_size;i++) wcd->ch_info[i].master_ch_mask=...`：
  - DTS `qcom,tx-channel-mapping` 有 12 个 u8（adc1,adc2,adc3,mic0,dmic1,mbhc,dmic2,dmic3,dmic4,dmic5,dmic6,dmic7），但 wcd937x_sdw_tx_ch_info[] 只有 11 个元素
  - i=11 写到 tx_ch_info[11].master_ch_mask（= tx 数组尾 0x84 +8 = 0x...60f4），正好 = 紧随其后的 rx_ch_info[0].ch_mask (+4) → 被写成 BIT(4-1)=8
  - rx 分支 8 个元素 / 8 值不越界；这是上游驱动 bug（DTS 映射比数组长 1）
- 即 HPH_L 的通道掩码应为 BIT(0)=1，被破坏成 BIT(3)=8 → SWR SIMPLE 端口使能的通道不是 HPH_L/RX1 那条 → 数据到不了 codec → 无声

**修复**
- 改 /home/yao14/gauguin/linux-7.3.7/sound/soc/codecs/wcd937x-sdw.c：两处循环条件加 `&& i < ARRAY_SIZE(wcd937x_sdw_tx/rx_ch_info)`（备份 wcd937x-sdw.c.bak-chmask，patch 脚本 out/patch_wcd937x_sdw_bounds.py）
- 重编内核（build-gauguin.sh，日志 out/build-chmask.log）：#106 SMP PREEMPT Sat Dec 19 09:48:20 CST 2026，boot.img sha256 10a8096b4bebb2f5528dfeb6f3a5f8c41a82bffc06ff2ad9055f182af30c65d6
- scp → /root/boot-apps42-audio-v5.img，flash_boot_dd.sh（自动备份 /root/boot-sde55-backup-1219-0948.img），回读校验一致 → reboot → 09:48:52 SSH 回来

**修复后验证**
- 完整 earpiece mixer + 播 5s 440Hz：kprobe hwp c0m=1 c0mm=1；addslv pnum=1 cmask=1 ✓（修复生效）
- aplay rc=0；dmesg 见 "qcom-soundwire 3210000.soundwire: qcom_swrm_irq_handler: SWR bus clsh detected"（bus clash 中断，需留意是否影响）
- 等待用户确认听筒是否有声；若有声→做开机自动 mixer/UCM、再测耳机/扬声器/麦克风

**本轮脚本**：out/audio_diag_s5~s15.sh、audio_verify_v5.sh、patch_wcd937x_sdw_bounds.py、wait_ssh_back.sh、post_reboot_check.sh

### 2026-12-19 续8：修 ch_mask 后仍无声；DAPM/SWR 全通；ECHO 回环方案失败已回滚（#108 恢复正常播放）

**修复后验证（#106/#108）**
- 重启后设完整 earpiece mixer + 播 5s：kprobe hwp c0m=1 c0mm=1；addslv pnum=1 cmask=1（#106 时）→ 修复生效
- 播放中 SWR：master 0x1124=0x1000003（EN_CHAN=1），slave CHP1 CHANNELEN(0x120)=1；播完归 0
- DAPM 全量（播放中）：
  - rxmacro：RX_MACRO_AIF1 Playback→RX AIF1 PB→RX_MACRO RX0 MUX→RX_RX0→RX INT0_1 MIX1(INP0=RX0)→RX INT0_1 INTERP→RX INT0 SEC MIX→RX INT0 MIX2→RX INT0 DEM MUX→HPHL_OUT 全 On；RX_MCLK On
  - codec-0：IN1_HPHL/CLS_H_PORT/RX1/RDAC3_MUX/RDAC3/EAR_RDAC/EAR PGA/EAR 全 On
- codec 寄存器（播前/播中一样）：3008=c1 3009=00 300a=80 300b=82 3408=03 3409=09 340d/e/f=bc 344e=04 344f=00 3450=00 30a4=4a
- /proc/interrupts：HPHL PDM WDOG INT 仅 1（历史，播放中不增长）→ PDM 时钟应有在跑（看门狗未触发）
- 试 RX HPH Mode=CLS_H_HIFI + RX_RX0 Digital Volume=124 + EAR_PA Volume=0 最大音量播放 → 用户确认仍无声
- 电池节点无 current_now（battery 只有 capacity/status/voltage_now/power 等），无法用电流判断 PA 是否耗电

**ECHO 回环验证尝试（失败，已回滚）**
- 改 DTS：WCD Capture BE 的 codec sound-dai 追加 <&rxmacro 4>（rx_macro_echo dai；备份 sm7225-xiaomi-gauguin.dts.bak-echo）→ 编译 #107（sha e6979af4...）刷入 boot-apps43-audio-echo.img
- 结果：声卡注册成功，但播放/录音 DSP 报错：
  qcom-q6adm cmd=0x10325 return error=0x2；q6routing DSP returned error[2]；q6adm q6asm_dai_prepare stream reg failed ret:-22（aplay set_params/hw_params 失败或 pcm_write EIO；arecord 也 EIO）
  → 把 rxmacro echo 加入 BE codec 列表会破坏 q6routing/q6adm 的拓扑路由，不可行
- 回滚：DTS 从 .bak-echo 恢复（存 .bak-echo-revert），重编 #108（sha 0211dbd364c09cd6d6e5bb3b94e1e691881dae8da12b3c5bd9f7094c85d8e969），刷 boot-apps44-audio-v4c.img，重启后 aplay 5s rc=0 恢复播放
- 教训：DTS BE codec 列表不能随意增加 echo dai；以后若做 echo 需另建独立 FE/BE link

**当前结论/待解**
- 软件链路已全通（DSP hw_ptr 走、DAPM On、SWR 通道使能=1、codec 数字/模拟寄存器看似上电），但听筒无声
- 待试方向：a) 用户若有 3.5mm 耳机 → 开 HPHL/HPHR_RDAC 路径验证是否耳机有声（分离数据/功放）；b) q6afe CDC DMA 的 data_format=0 而 vendor 为 UNPACKED（可试改 q6dma_hw_params 显式设 data_format=1）；c) 怀疑 wcd937x 驱动缺 vendor 额外寄存器配置（如 EAR SPKR PA Gain 等 vendor 控件）
- 备份日志：CONVERSATION_LOG.md.bak-chmask-fix、.bak-echo-test

---

## 续9：声音调试——用户反馈"没声音"后的深度排查（2026-12-19 10:0x ~ 10:4x）

### 用户输入
- "没声音"（在 CLSH PA Switch 测试之后再次确认无声）

### 本轮结论摘要
经 20+ 轮寄存器/源码对照，DSP、SoundWire、codec 三层的软件配置**全部正确**，
但声音仍然完全没有；唯一确证的缺失项是 mainline 缺少 vendor 的
`swrm_slvdev_datapath_control`（播放时动态重算并写 master 的 FRAME_CTRL 帧形状），
以及 mainline 不支持 vendor 私有的 `qcom,mipi-sdw-block-packing-mode`。

### 执行的指令与结果（按时间顺序）

1. 查主控 SWR 端口配置默认值
   - grep ports-sinterval-low|word-length|lane-control drivers/soundwire/qcom.c
   - 结论：ports-offset1/offset2/sinterval-low/block-pack-mode 为必需属性，
     hstart/hstop/word-length/block-group-count/lane-control 为可选。

2. 查 vendor DTS 的 swr1/swr2（tmp/lagoon-audio-overlay.dtsi 第 1-140 行）
   - swr1: qcom,swr-port-mapping = <1 HPH_L 0x1>,<1 HPH_R 0x2>,<2 CLSH 0x1>,...
     另有 qcom,disable-div2-clk-switch = <1>、qcom,mipi-sdw-block-packing-mode = <1>。
   - swr2: port1 为 PCM_OUT1 0xF。

3. 对照供电（已排除）
   - vendor wcd937x: cdc-vdd-rxtx=L11A(1.8V)、cdc-vddio=L11A(1.8V)、
     cdc-vdd-buck=L14A(1.8V)、cdc-vdd-mic-bias=BOB(3.296V)；micbias1~4=1800mV；没有 vdd-px。
   - mainline: vdd-buck=l14a、vdd-rxtx=l11a、vdd-px=l11a、vdd-mic-bias=bob；
     wcd937x_supplies[] = {"vdd-rxtx","vdd-px","vdd-mic-bias","vdd-buck"}，bulk enable。
   - 结论：mainline 的 vdd-px 对应 vendor 的 vddio，同一路 L11A 1.8V，映射正确。

4. TX 录制自检（失败，不能作判据）
   - 控件：TX DEC1 MUX / TX SMIC MUX1 / TX_AIF1_CAP Mixer DEC1 / ADC2_MIXER / ADC2 MUX
   - 结果：arecord 报 pcm_read 输入/输出错误；dmesg 出现
     qcom-q6adm cmd = 0x10325 return error = 0x2、q6routing DSP returned error[2]。
   - 结论：TX 的 BE(TX_CODEC_DMA_TX_3) 在 DSP 侧配置失败，与 RX 播放不同，暂不处理。

5. 播放中读 codec 寄存器（regmap sdw:3:0:0217:010a:00:3-wcd937x_csr）
   - 3001=80 3008=c1 3009=f4 300a=80 300b=82 30a4=4a
   - 340d=bc 340e=bc 340f=bc 344e=0c 344f=00 3450=00 3451=00 3465=03 34c0=04
   - 解读：0x3008 ANA_RX_SUPPLIES=0xc1（bit0=1 已开）；0x3009 ANA_HPH=0xf4（bit7 HPH_L_EN=1）；
     0x300a ANA_EAR=0x80（EAR_EN=1）；0x3450 CDC_EAR_PATH_CTL=0（bit0=0 选 RX1，符合 RDAC3_MUX=RX1）；
     0x3465 PDM_WD_CTL0=0x03（EAR 的 PDM 看门狗已开，说明走 EAR 而非 AUX）。
   - 结论：模拟使能位全部正确。

6. slave 绑定确认（dmesg）
   - bound sdw:2:0:0217:010a:00:4（swr1 = RX slave）
   - bound sdw:3:0:0217:010a:00:3（swr2 = TX slave）

7. 播放中 slave 数据端口寄存器（master-2-0/sdw:2:0:0217:010a:00:4/registers）
   - 100=0 101=0 102=0 103=1（DP1: PortCtrl=0、PortConfig=1 简化端口）
   - 120=3 122=3 128=1（CHANNELEN_B0=0b11，ch0+ch1 已使能）
   - DP0 段全 0；SCP 41=7 45=8 46=1（slave 在线）

8. 播放中 master 端口寄存器（master-2-0/qualcomm-sdw/qualcomm-registers）
   - 0x1124 = 0x3000003（port1：高字节 0x03 = 通道掩码 ch0+ch1）
   - 0x1224 = 0x100001f（port2 CLSH）
   - 0x101c = 0x0f（FRAME_CTRL bank0 → COL_CTRL=7、ROW_CTRL=1 即 16 列/48 行，标准值）
   - 结论：master 侧双通道配置正确。

9. 中断计数对照（判据无效）
   - 播放 3 秒前后 soundwire 中断 55→57，WCD937x 中断不变。
   - 结论：Qualcomm SWR 音频传输由硬件自动完成、不发中断，不能据此判断有无数据。

10. 源码对照（mainline vs vendor）
   - mainline wcd937x_rx_clk_enable 与 vendor 完全等价（DIG_CLK bit3 / ANA_CLK bit0 /
     RX_SUPPLIES bit0 / RX0-2_CTL bit6 清零 / ANA_CLK bit1）。
   - mainline ear_dac_event、hphl_dac_event 与 vendor 基本一致（HPH_GAIN_CTL bit2、
     DIG_CLK_CTL bit0、RDAC_HD2、COMP_CTL、FLYBACK_EN、wcd_clsh_ctrl_set_state）。
   - wcd938x_dpn_prop 与 wcd937x_dpn_prop 一样都是 SDW_DPN_SIMPLE，故 0x103=1 非 bug。
   - q6afe.c:1702 若 active_channels_mask 为 0 会自动填 (1<<num_channels)-1，排除。
   - 端口参数与 sm8250.dtsi 的 swr1（WCD938x 参考）逐项一致，排除。
   - mainline 不支持 qcom,mipi-sdw-block-packing-mode（vendor 私有）；
     但支持 qcom,ports-block-pack-mode（与参考一样用 0xff 默认）。

11. debugfs 旁路写寄存器（失败）
   - 依次写 command/command_type/start_address/num_bytes/go，go 报 I/O error，
     dmesg 出现 firmware  not found（文件名为空），接口不可用，放弃。

### 关键发现（本轮最重要两点）
- vendor 的 swrm_slvdev_datapath_control（src/techpack/audio/soc/swr-mstr-ctrl.c:1445）
  在每次 enable 时依据当前音频流重算并写入 master 的 SWRM_MCP_FRAME_CTRL_BANK
  （ROW_CTRL / COL_CTRL / CLK_DIV_VALUE / SSP_PERIOD）。
  mainline 只在 probe 时按 DTS 默认值写一次（qcom.c:884-889、1019-1026），播放时不重算。
- mainline 无 qcom,mipi-sdw-block-packing-mode 支持。

### 当前状态
- 内核仍为 #108（含 wcd937x-sdw.c ch_mask 边界修复 + DTS v4 full codec，无 echo）。
- 设备在线（192.168.0.***），card0 X5G，aplay rc=0、hw_ptr 正常推进。
- 用户侧听感：耳机与听筒均无任何声音。

### 下一步计划
1. 移植 vendor 的 swrm_slvdev_datapath_control 逻辑到 mainline drivers/soundwire/qcom.c
   （播放前按采样率/声道重算帧形状）。
2. 或先做零成本对照：耳机路径改用 RX HPH Mode = CLS_AB，绕开 Class-H charge pump。
3. 每轮继续备份后追加本日志。


### 续10：根因确认与修复（10:30-10:35）——SWR bank1 通道使能为 0

**决定性证据（播放中对比主控与 slave）**

| 寄存器 | bank0 | bank1 |
|---|---|---|
| master FRAME_CTRL | 0x101c=0x0f | 0x105c=0x0f |
| slave DP1 CHANNELEN | 0x120=3 | **0x130=0（异常）** |
| slave DP1 SAMPLECTRL1 | 0x122=3 | 0x132=3 |

主控两个 bank 都配置了帧形状并在两者间乒乓切换；
slave 只有 bank0 的通道使能是 3，bank1 是 0。
主控切到 bank1 时，所有播放数据被 slave 丢弃 → 所有寄存器"看着对"但绝对静音。

**为什么 mainline 会这样**
vendor 在 swrm_slvdev_datapath_control() 里调用 swrm_copy_data_port_config(master, inactive_bank)，
把端口配置（含 CHANNELEN）复制到另一个 bank。
mainline 的 sdw core 只在 sdw_bank_switch 时写当前 bank 的 CHANNELEN（stream.c:329-331），
不复制另一 bank，因此出现 bank1=0。

**修复**
文件：sound/soc/codecs/wcd937x-sdw.c
备份：wcd937x-sdw.c.bak-bank
补丁脚本：out/patch_bank_copy.py
改动：wcd937x_sdw_hw_params() 中 sdw_stream_add_slave() 成功后，
对每个 active port 把 ch_mask 同时写入 SDW_DPN_CHANNELEN_B0 与 _B1。
（对齐 vendor swrm_copy_data_port_config 的行为）

**构建与刷机**
- wsl bash /home/yao14/gauguin/scripts/build-gauguin.sh → boot.img 49872896 B（10:33）
- scp 到 /root/boot-apps45-audio-bank.img
- flash_boot_dd.sh：备份 /root/boot-sde55-backup-1219-1033.img，
  写入后回读校验 sha256 一致（23f92023...86cc）
- 重启后 10:33:59 SSH 恢复，内核 **#109 SMP PREEMPT Sat Dec 19 10:33:23 CST 2026**

**验证（out/audio_bank_verify2.sh）**
- 设备重启导致 /tmp/t6.wav 丢失，改用 python3 现场生成 /tmp/t8.wav（440Hz 双声道 48k 8s）
- 播放中读 slave：
  120=3 / 122=3 / **130=3** / 132=3
- 结论：bank1 的 CHANNELEN 已由 0 变为 3，修复生效，与 vendor 行为一致。
- aplay 正常播完无 EIO。

**待用户确认**：本次听筒是否有声音。
若仍无声，下一步方向：SWR slave 的 DP1 PortCtrl(0x102)=0（flow_mode=0）、
以及 mainline 无 qcom,mipi-sdw-block-packing-mode 支持。


---

## 续11：一次深度排查（2026-12-19 10:40 ~ 10:58）——clean 状态 + audio-routing + #110

### 用户输入
- "没声，一次排查完"

### 本轮排查措要点
1. 确认 mainline 的 flow_mode 常量：SDW_PORT_FLOW_MODE_ISOCH=0、SDW_PORT_DATA_MODE_NORMAL=0
   → 之前怀疑的 slave DP1 PortCtrl(0x102)=0 属正常值，排除。
2. 确认 FE→BE 播放路由控件名 'RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1' 存在且为 [on]。
3. 播放中 dump 全卡 DAPM（/sys/kernel/debug/asoc/<card>/...），全部 On：
   - q6 路由：RX_CODEC_DMA_RX_0 Audio Mixer On(in1 out2)
   - q6afe：RX_CODEC_DMA_RX_0 Playback On stream active
   - rxmacro：RX_MACRO_AIF1 Playback On、RX AIF1 PB On、RX0/RX1 MUX→RX_RX0/RX_RX1→INT0_1/INT1_1 MIX1 INP0→INTERP→SEC MIX→MIX2→DEM MUX→HPHL_OUT/HPHR_OUT 全 On
   - codec：EAR PGA/EAR_RDAC/RDAC3/RX1/RX2 等全 On
   - dmesg 无错误（仅 SWR read FIFO underflow 噪音）
4. 发现 DAPM 断点：rxmacro 的 HPHL_OUT 没有下游连接、codec 的 IN1_HPHL 无来自 HPHL_OUT 的输入
   → 我们的 &sound 没有 audio-routing！对照 qcm6490-idp.dts / sm8250-mtp.dts 都有：
     "IN1_HPHL","HPHL_OUT"、"IN2_HPHR","HPHR_OUT" 等。
5. 对照 mainline 官方 wcd937x 参考板 qcm6490-idp.dts（同用 wcd937x）：
   - 其 codec 节点、swr0/swr1 的 mapping/channel-mapping 与我们一致
   - 其声卡节点有 audio-routing（我们缺）
6. 摸清 mixer 污染：/var/lib/alsa/asound.state 在开机时由 alsa-restore.service 自动恢复，
   文件中保存的是历次实验遗留：RX HPH Mode=CLS_H_HIFI、HPHL/HPHR Switch/PA 全开、
   RX MIX TX0 MUX=RX_MIX0（echo） 等。→ 之前每次测试都在“脏状态”上叠加！
7. 读 wcd937x.c 的 rx_hph_mode_put：发现 `if (!mode_val) mode_val = CLS_AB;`
   → 用户态选 CLS_H_NORMAL(0) 会被偷偷改成 CLS_AB；
   vendor 的手set 路径靠“不写该控件”保留上电默认 hph_mode=0(NORMAL)。
   → 无法通过 mixer 设成 NORMAL（除非改驱动）。
8. 另查：wcd_clsh_v3_state_ear(NORMAL/HIFI等) 各模式写入的寄存器；
   读/比较 vendor PDM_WD_CTL0 写法（0x17/0x13 vs mainline 0x07/0x03，bit4 差异，暂未改）等。

### 本轮内核修改（都在 WSL 内核树上，已备份）
- DTS sm7225-xiaomi-gauguin.dts（备份 .bak-rtng），补丁 out/patch_dts_routing.py：
  &sound 里加：
	audio-routing = "IN1_HPHL", "HPHL_OUT",
			"IN2_HPHR", "HPHR_OUT",
			"IN3_AUX", "AUX_OUT";
- sound/soc/codecs/wcd937x.c（备份 .bak-hphmode），补丁 out/patch_hphmode.py：
  wcd937x_rx_hph_mode_put() 去掉 `if (!mode_val) mode_val = CLS_AB;`
  → 让 CLS_H_NORMAL 可真正被选中（对齐 vendor handset 默认 NORMAL）。

### 构建/刷机/重启
- build-gauguin.sh → 10:53 产出 boot.img
- scp /root/boot-apps46-audio-routing.img + /root/audio_clean_test.sh
- flash_boot_dd.sh：备份 /root/boot-sde55-backup-1219-1053.img，回读校验一致
- 重启后 10:53:50 SSH 恢复 → 内核 **#110 SMP PREEMPT Sat Dec 19 10:53:07 CST 2026**

### 干净状态测试（out/audio_clean_test.sh / audio_clean_test2.sh）
- 第一次 clean 脚本把 HPHL Switch 也关了 → 播放中 slave DP1: 120=0/130=0、master 0x1124=0x03，
  端口 1 通道使能=0（我误把 HPHL Switch 当纯耳机开关）。
  → 认识纠错：HPHL Switch 实际是 wcd937x_set_swr_port 的 SWR port1 ch0 使能，
    听筒路径 RDAC3_MUX=RX1 也要经 IN1_HPHL←port1 ch0 进数据，必须开。
- 补回 HPHL Switch=1（保持 HPHR Switch=0、耳机 RDAC/COMP 全 0、RX1/echo mux 关）后：
  播放中 slave DP1: 102=0 103=1 120=1 122=3 130=1 132=3
  master port1: 0x1124=0x1000003（EN_CHAN=1）
  codec: 3008=c1 3009=00 300a=80 300b=82 30a4=4a 3450=00 3465=03
  （ANA_HPH=0 与 NORMAL 模式相符，ANA_RX_SUPPLIES=0xc1 buck+flyback，EAR PA 开）
  aplay rc=0，dmesg 无错误。
- PDM watchdog 中断计数：播放前后 183/184/185 = 1/1/0 无增长（watchdog handler 是空函数）。

### 当前状态
- 内核 #110（含 bank 双写 + ch_mask 边界修复 + audio-routing + hph_mode NORMAL 可达）
- 设备已用 vendor handset 精确配置（单通道 ch0、CLSH 端口、NORMAL 模式）播放 440Hz 测试音
- 待用户确认这一次是否听到声音。

### 其他观察
- 10:51 左右设备 WiFi 掉线重连过一次（ath10k 重新关联 1010s），非系统卡死；串口正常。


---

## 续12（2026-12-19 11:xx）用户："还是没声，为什么声音这么难做"

### 本轮结论：找到 SWR 主控 port1 的 HSTART/HSTOP = 0 这个硬故障

现象 recap：DSP DMA 在跑（`state: RUNNING`、`hw_ptr` 前进）、codec 模拟全开（`3008=c1`、`3009=f4` HPH PA、`300a=80` EAR、`340d/e/f=bc` DAC 使能）、DAPM 全 On、dmesg 无错 —— 但绝对无声。

#### 关键实测数据（播放中）

master（`3210000.soundwire`，`qualcomm-registers`）：
| 寄存器 | 值 | 含义 |
|---|---|---|
| 0x101c / 0x105c | 0x0f | FRAME_CTRL：rows_index=1(50 行) / cols_index=7(16 列) —— **正确** |
| 0x1124 (port1 CTRL) | 0x3000003 | EN_CHAN=0x03，通道使能 OK |
| **0x1134 (port1 HCTRL)** | **0x00** | **HSTART=0/HSTOP=0 → 数据窗口为 0** |
| 0x1128 / 0x112c | 0x01 / 0x01 | lane_control=1、bps-1=1(BPS=2) |
| 0x1224 (port2 CTRL) | 0x100001f | si=0x1f, EN_CHAN=0x01 |
| **0x1234 (port2 HCTRL)** | **0x63** | **正确：(6<<4)|3** |
| 0x1164 (bank1 port1) | 0x03 | EN_CHAN=0（bank1 未同步） |

slave（`sdw:2:0:0217:010a:00:4`）：
- HPH 测试：DP1 `120=3 / 130=3`；DP2 `220=0 / 230=0`（未开 CLSH PA，正常）
- 听筒测试（设 `CLSH PA Switch=1` 后）：DP1 `120=1`；**DP2 `220=1 / 230=1`** —— CLSH 端口确实使能了

#### 定位链条
1. 帧形状没问题（0x0f = 50x16），排除帧形状假设。
2. `sdw_find_row_index(50)`=1、`sdw_find_col_index(16)`=7（`drivers/soundwire/stream.c` 的 `sdw_rows[]/sdw_cols[]` 表）→ 0x0F 是标准编码。
3. codec 内部 DAPM 路由完整（`wcd937x_audio_map`）：
   `HPHL ← HPHL PGA ← HPHL_RDAC ← RDAC1 ← RX1 ← IN1_HPHL ← {VDD_BUCK, CLS_H_PORT}`
   `RDAC3_MUX "RX1" → RX1` → EAR，说明听筒也最终依赖 `RX1 ← IN1_HPHL`。
4. `IN1_HPHL` 对应 SWR **port 1 ch0**（`WCD_SDW_CH(WCD937X_HPH_L, WCD937X_HPH_PORT=1, BIT(0))`）。
5. 所以耳机与听筒都卡在 **port1**，而 port1 的 HCTRL = 0。
6. 读 DTB 原始字节确认 DTS 正常：`qcom,ports-hstart = ff 03 ff ff ff`（5 字节 8 位数组），即 port1 的 hstart/hstop = 0xff = `SWR_INVALID_PARAM`，port2 = 0x03/0x06。
7. 驱动 `qcom_swrm_transport_params()` 对 INVALID 走兜底：`(SWR_HSTOP_MAX_VAL=0xF << 4) | SWR_HSTART_MIN_VAL=0` = **0xF0**，但实测读回 **0x00** → SM7225 的 SWR 主控不接受该值。

#### 修复（内核）
文件 `drivers/soundwire/qcom.c`，备份 `qcom.c.bak-hctrl`，补丁 `out/patch_swrtp_log.py` + `out/patch_hctrl_fix.py`：
- 增加 `dev_info` 打印 `SWRTP port/bank/reg/pcfg{hs,he,si,o1,o2,wl}/params{hs,he}` 与 `SWRTP-HCTRL ... value`。
- HCTRL 取值改为：DTS 有值用 DTS；DTS 为 INVALID 时用 **core 计算出的** `params->hstart/hstop`；两者都无效才退回 0xF0。
- `qcom_swrm_compute_params()` 中 slave 侧仅在 `pcfg->hstart/hstop != INVALID` 时才覆盖 core 算好的值。

#### 本轮新增/使用脚本
- `out/audio_deep_hp.sh`、`out/audio_deep_hp2.sh`（深挖 HPH 全量寄存器，日志 `out/deep.log`）
- `out/master_playing.sh`（播放中 master/slave 快照，`out/playing.log`）
- `out/mst_bank.sh`（master 双 bank）、`out/read_dtb.sh`（DTB 原始字节）
- `out/ear_test.sh`（听筒 CLSH 路径验证，`out/ear.log`）
- `out/mw.py`（/dev/mem 直写尝试 → 失败：设备无 /dev/mem）
- `out/patch_swrtp_log.py`、`out/patch_hctrl_fix.py`

#### 编译
`wsl bash -lc "bash /home/yao14/gauguin/scripts/build-gauguin.sh"`（注意：不能在 PowerShell 侧加 `| tail`）。

### 续12-b：#111 验证结果（决定性）

刷入 `boot-apps47-hctrl.img`（sha256 ef82381b...），重启后 `7.3.7 #111 SMP PREEMPT Sat Dec 19 11:08:35`。

新加的内核打印（启动即触发，无需播放）：
```
SWRTP port=1 bank=1 reg=0x1164 pcfg{hs=255,he=255,si=3,o1=0,o2=0,wl=1} params{hs=0,he=0}
SWRTP-HCTRL port=1 bank=1 value=0x0
SWRTP port=2 bank=1 reg=0x1264 pcfg{hs=3,he=6,si=31,o1=0,o2=0,wl=7} params{hs=0,he=0}
SWRTP-HCTRL port=2 bank=1 value=0x63
（bank0 同）
```

结论：
1. `pcfg{hs=255,he=255}` —— DTS 解析正确，port1 的 hstart/hstop 确实是 `0xff`(SWR_INVALID_PARAM)。
2. **`params{hs=0,he=0}` —— mainline SoundWire core 根本不会计算 hstart/hstop**（`stream.c` 里只有 `SDW_DPN_HCTRL_HSTART/HSTOP` 的写入，没有计算），所以「用 core 计算值兜底」这条修复无效。
3. port2 因为 DTS 明确给了 3/6，才得到 0x63；port1 因为 DTS 是 0xff，最终写成 0x0。
4. vendor `lagoon-audio-overlay.dtsi` 的 swr1 只有 `qcom,swr-port-mapping = <1 HPH_L 0x1>, <1 HPH_R 0x2>, <2 CLSH 0x1>, ...`，**不给 hstart/hstop**，由 vendor 驱动 `swr-mstr-ctrl.c` 自行计算（`mport_cfg[i].hstart = config[i].hstart`，写入格式 `(hstop<<4)|hstart`）。→ 这是 mainline 移植的缺口。

### 修复尝试 B：给 port1 明确的合法 HSTART/HSTOP

DTS 备份 `sm7225-xiaomi-gauguin.dts.bak-hctrl`，补丁 `out/patch_hctrl_dts.py`：
```
- qcom,ports-hstart = /bits/ 8 <0xff 0x03 0xff 0xff 0xff>;
+ qcom,ports-hstart = /bits/ 8 <0x08 0x03 0xff 0xff 0xff>;
- qcom,ports-hstop = /bits/ 8 <0xff 0x06 0xff 0xff 0xff>;
+ qcom,ports-hstop = /bits/ 8 <0x0b 0x06 0xff 0xff 0xff>;
```
取 0x08~0x0b（4 列），避开 port2 已占用的 0x03~0x06，期望写入 0x1134 = (0x0b<<4)|0x08 = 0xb8。

验证脚本 `out/verify_hctrl.sh`（听筒 EAR + 耳机 HPH 双路径各播 8s，抓 master/slave/codec）。

### 续12-c：#112 验证 + 一个必须纠正的假象

刷 `boot-apps48-hctrl2.img`（sha256 792dbe86...），`7.3.7 #112 SMP PREEMPT Sat Dec 19 11:12:35`。

启动打印：
```
SWRTP port=1 bank=0 reg=0x1124 pcfg{hs=8,he=11,si=3,o1=0,o2=0,wl=1} params{hs=0,he=0}
SWRTP-HCTRL port=1 bank=0 value=0xb8
```
→ DTS 改动生效，驱动确实写 0xb8。

**假象纠正**：`verify_hctrl.sh` / `bus_check.sh` 都直接用了 `/tmp/hp.wav`，而该文件在重启后丢失（tmpfs），
`aplay` 报「没有那个文件或目录」，导致抓到的 `EN_CHAN=0` 全是假象，不是内核问题。
→ 以后所有播放脚本必须现场 `python3` 生成 wav（已在 `bus_check2.sh` 中修正）。

**真实播放（bus_check2.sh，现场生成 30s/440Hz 双声道）**：
- `state: RUNNING`、`hw_ptr 237120`
- master `0x1124 = 0x3000003`（EN_CHAN=0x03）
- slave DP1 `120=3 / 122=3 / 128=1`
- **master `0x1134 = 0x00`（写 0xb8 读回 0）**；`0x1234 = 0x63`（port2 保留）
- codec `3008=c1 / 3009=f4 / 300a=80 / 340d=bc / 340e=bc / 344e=0c / 3450=00 / 3465=03`
- `0x1044 = 0x00`（SWRM_MCP_BUS_CTRL，bit1 BUS_CLK_START=0，但 slave 寄存器可正常读写，说明时钟实际在跑，此寄存器不宜作为判据）
- `0x1090 = 0x04`（SLV_STATUS，MASK 低 2 位=0）

**结论**：HCTRL 在 SM7225 的 port1 上不可写（写 0xb8 读 0，port2 的 0x63 是既有值），**HCTRL 是红鲱鱼，不是根因**。
数字链路（DSP DMA → SWR master EN_CHAN → slave CHANNELEN → codec DAC → 模拟 PA）每一段的可观测状态都正常。

### vendor 侧核对（wcd937x.c）
- `WCD937X_ANA_RX_SUPPLIES(0x3008)`：vendor 只用 **bit0**（RX 供电），`CLS_AB` 模式才加 **bit1**；实测 `0xc1`，bit0=1 ✓，bit1=0 ✓（当前 CLS_H_HIFI）。
- `WCD937X_ANA_HPH(0x3009)` 的 bit2/bit3(0x0C) 用于 lowpower 判定，实测 `0xf4` 中 0x0C=0x0C ✓。
- vendor `wcd937x_enable_rx_path` 对 `DIGITAL_CDC_RX0/1/2_CTL` 清 bit6，实测 `0xbc` bit6=0 ✓、bit7=1 ✓。

→ codec 模拟与数字使能寄存器均与 vendor 预期一致。

### 下一步（需用户听感协助，零成本区分）
问用户：播放时耳机里**有没有任何底噪/电流声/上电咔哒声**。
- 有底噪 → 数字数据未到达，继续查 DSP/AFE 侧（`q6adm` 路由矩阵、`active_channels_mask`、`q6asm` 流格式）。
- 完全死寂 → 模拟 PA/供电或 vendor 校准（efuse）问题，查 `wcd937x_efuse`、`HPH` 偏置。

---

## 续13（2026-12-19 12:xx）用户："还是没声音，"声音、麦克风、通话、指纹、NFC、摄像头、查找剩余硬件并适配"这几个并行做"

### 本轮前已完成的几次尝试（均未出声）
1. **HPHL Volume 反相 bug**：`SOC_SINGLE_TLV("HPHL Volume", ..., max=20, invert=1)` → 设 20 是最小、设 0 才是最大。`alsa-restore` 默认恢复 20。改 0 后 `0x30d3` 由 `0xa0`→`0xb4`（增益 0→20）。仍无声。
2. **DPU 卡死**：长时间调试后 `drm:dpu_encoder_phys_vid_wait_for_commit_done` vblank timeout 刷屏，按键只有背光。串口 `reboot -f` 恢复（非内核 panic）。
3. **#111/#112 HCTRL 实验（红鲱鱼）**：DTS 把 swr1 port1 的 hstart/hstop 从 `0xff` 改成 `8/11`，内核打印 `SWRTP-HCTRL port=1 value=0xb8`，但读回始终 0；port2 的 0x63 保留。结论：SM7225 上 port1 HCTRL 字段不可写，mainline core 也不计算 hstart/hstop（`params{hs=0,he=0}`）。vendor 的 swr1 dts 同样不给 hstart/hstop（vendor 驱动自算）。
4. **#113 SSP_PERIOD 修复**：vendor `swrm_get_ssp_period()` = `(bus_clk*2)/((row*col)*frame_sync)` = `(9600000*2)/(50*16*4000)=6`，mainline 从未写 `SSP_PERIOD(bit[23:16])` 字段。已补进 `qcom_swrm_init()` 与 `qcom_swrm_pre_bank_switch()`（`drivers/soundwire/qcom.c`，备份 `qcom.c.bak-ssp`，补丁 `out/patch_ssp_period.py`）。实测 `FRAME_CTRL` `0x0f` → `0x5000f`。仍无声。
5. **CLS_AB 模式测试**：`RX HPH Mode=CLS_AB` 后 `ANA_RX_SUPPLIES` 由 `0xc1`→`0xcd`（bit1 置位）。仍无声。

### 当前内核
`7.3.7 #113 SMP PREEMPT Sat Dec 19 12:13:39 CST 2026`，设备镜像 `/root/boot-apps49-ssp.img`。历史：#112 `/root/boot-apps48-hctrl2.img`、#111 `/root/boot-apps47-hctrl.img`、#110 `/root/boot-apps46-audio-routing.img`。

### 待办（用户要求并行推进）
声音（WCD9370 播放）→ 麦克风/采集(TX) → 通话 → 指纹 → NFC → 摄像头（后摄有坏的，需自动切换 + 小摄像头单独拍照）→ 剩余硬件盘点。

### 续13-b：用户贴出设备完整规格表（供硬件盘点对照）
SoC Qualcomm SM7225 Snapdragon 750G 5G；RAM 6/8GB；CPU 2x2.2GHz Kryo570 + 6x1.8GHz；GPU Adreno 619；
网络 2G GSM/CDMA、3G UMTS/CDMA2000、4G LTE、5G NR；
Storage 128/256GB；SD card up to 512GB；
Screen 6.67" 2400x1080 IPS LCD；
Bluetooth 5.1 (A2DP + aptX)；Wi-Fi 802.11 a/b/g/n/ac；
Peripherals: 3.5mm jack, A-GPS, Accelerometer, Compass, Dual SIM, Dual-frequency GNSS, FM radio,
Fingerprint reader, BeiDou, Galileo, GLONASS, GPS, SBAS, QZSS, Gyroscope, Hall effect sensor,
Light sensor, NFC, Proximity sensor, USB OTG；
Cameras 5：108MP（主）+8MP+2MP+2MP（后摄4个，dual LED flash）+16MP（前摄，无闪光）；
Battery 4820mAh。
（已同步给 4 个调研 agent：麦克风/通话、指纹/NFC、摄像头、剩余硬件盘点）


---

## 续14（2026-12-19 12:4x）指纹 / NFC 只读调研（子任务）

**任务**：只读调研 gauguin 指纹与 NFC 的型号/总线/mainline 支持/适配方案，不改代码、不刷机。

**设备探测**：多次尝试 `192.168.0.***`（ping/ssh）均 `Destination Host Unreachable / PING_DOWN`（最后一次日志显示 12:13 刷 #113 后在线，随后失联），故本轮未能拿到设备实时 `/proc/device-tree`、`dmesg`、`i2c/spi` 枚举。
→ 改为「vendor 分区镜像 + 厂商内核源码」交叉取证；探测脚本已备好：`out/probe_fp_nfc.sh`（恢复在线后 `scp` 到 `/tmp` 执行即可）。

**关键证据（均为只读）**
- vendor 镜像 `/home/yao14/gauguin/tmp/vendor-gauguin.img`（ext4，`debugfs` 读取）：
  - `/build.prop`：`persist.vendor.fingerprint.type=side`、`persist.vendor.fingerprint.sensor_modules=fpc,goodix`（双供应商）、`ro.vendor.build.fingerprint ... V14.0.2.0.SJSMIXM`。
  - `/lib64/hw/fingerprint.fpc.default.so` + `fingerprint.goodix.default.so` 共存；`/lib64/libgf_hal.so`（打开 `/dev/goodix_fp`）、`libgf_ca.so`、`libgoodixhwfingerprint.so`。
  - `/bin/hw/android.hardware.biometrics.fingerprint-service.xiaomi` 读 `persist.vendor.sys.fp.vendor` 选择 HAL。
  - `/libnfc-nxp.conf`：`NXP_NFC_DEV_NODE="/dev/nq-nci"`，`NXP_FW_NAME="libsn100u_fw.so"`；`/lib64/nfc_nci_nxp_snxxx.so`、`libsn100u_fw.so`（ELF 含 `gphDnldNfc_DlSequence`）。
- 厂商内核源码 `/home/yao14/gauguin/los24`（LineageOS 24 for gauguin）`arch/arm64/boot/dts/vendor/qcom/gauguin-sm6350.dtsi`：
  - L760-766 `fingerprint_goodix`：`goodix,gpio-reset=<&tlmm 18>`、`goodix,gpio-irq=<&tlmm 17>`、`fp_vdd_vreg-supply=<&pm6350_l8>`。
  - L768-781 `fingerprint_fpc`：`fpc,fpc1020`，`fpc,gpio_rst=18`、`fpc,gpio_irq=17`。
  - L932-952 `&qupv3_se8_i2c { nq@28 }`：`compatible="qcom,nq-nci"`、`reg=<0x28>`、`qcom,nq-irq=<&tlmm 9>`、`qcom,nq-ven=<&tlmm 6>`、`qcom,nq-firm=<&tlmm 8>`、`qcom,nq-clkreq=<&tlmm 7>`。
  - L830-832 `&pm6350_l8 { qcom,init-voltage=<3000000>; }`。
- 驱动：`los24/drivers/nfc/nq-nci.c`（`qcom,nq-nci`，char dev `/dev/nq-nci`，含 `NFCC_SN100_A=0xa3/SN100_B=0xa4`，IRQ `IRQF_TRIGGER_HIGH`，`firm_gpio` 控制 SN100 FW 下载，`clk_get(...,"ref_clk")`）；`los24/drivers/input/fingerprint/goodix/gf_spi.c`（platform 驱动，仅 GPIO/IRQ/netlink）；`los24/drivers/misc/fpr_FingerprintCard/fpc1020_platform_tee.c`（platform + sysfs `hw_reset/irq/request_vreg/...`，TEE 走 QSEE）。
- mainline `/home/yao14/gauguin/linux-7.3.7`：
  - gauguin dts 无任何 fingerprint/nfc 节点（grep 0 命中）。
  - 无任何指纹驱动（整树仅 `ti_fpc202.c` 为 USB 端口控制器，与指纹无关）；无 goodix/fpc fingerprint 驱动、无 `drivers/input/fingerprint`。
  - NFC：有 `drivers/nfc/nxp-nci`（`nxp,nxp-nci-i2c`，NCI 3 字节头，`enable-gpios`/`firmware-gpios`，fw 下载走 `request_firmware`）；`sm6350.dtsi` L1061 `i2c8: i2c@988000`（disabled，pinctrl `qup_i2c8_default` = gpio19/20 qup12，与 vendor se8 完全一致）；当前 `.config`：`# CONFIG_NFC is not set`。
  - mainline PM6350 `vreg_l8a: ldo8`（2.5-3.544V）即 vendor `pm6350_l8`，未被其他节点占用。

**结论/方案**（详见给主 agent 的报告）：NFC = NXP SN100U（I2C 0x28，i2c8）；mainline 有 nxp-nci 框架可用但需验证 SN100U 兼容性与固件格式，难度中。指纹 = 侧边电容，双源 Goodix/FPC（GPIO RST=18/IRQ=17/VDD=LDO8 3.0V），实际在机模块需设备在线读 persist (`persist.vendor.sys.fp.vendor`) 或探测；mainline 无驱动，且 vendor 方案依赖 QSEE TEE，难度高。

**脚本/产物**：`out/probe_fp_nfc.sh`、`out/survey_src*.sh`、`out/survey_vendor*.sh`（均为只读调研脚本）；未改任何内核/设备文件。

### 续14：指纹/NFC 调研完成 + 设备失联

**设备状态**：192.168.0.*** ping 不通、SSH No route to host；Windows 侧完全无 COM 串口（`[System.IO.Ports.SerialPort]::GetPortNames()` 为空，USB Composite Device 仍在但无 CDC-ACM）→ 设备可能关机/电量耗尽/USB 线断开，需用户物理检查。

**指纹调研结论**（agent 基于 vendor 镜像 /home/yao14/gauguin/tmp/vendor-gauguin.img、los24 源码、mainline 7.3.7，未实测设备）：
- 侧边电容，双供应商 FPC + Goodix（build.prop: `persist.vendor.fingerprint.sensor_modules=fpc,goodix`）；gauguin.config 只编 `CONFIG_FINGERPRINT_GOODIX=y`
- GPIO: reset=tlmm 18, irq=tlmm 17, vdd=pm6350_l8(3.0V，mainline vreg_l8a 空闲)；SPI 控制器未在基础 DTS 中确定
- mainline 完全无指纹驱动（无 goodix,fingerprint / fpc,fpc1020 匹配），难度高

**NFC 调研结论**：
- 型号 NXP SN100U；I2C 0x28 挂在 qupv3_se8_i2c → mainline `i2c8: i2c@988000`（当前 disabled）
- GPIO: irq=9, ven=6, firm=8, clkreq=7；vendor 驱动 `nq-nci.c`（nq-nci.h 有 NFCC_SN100_A/B）
- mainline 有 nxp-nci 但：`.config` 中 NFC 未开；驱动未列 SN100U；固件格式不同（vendor 在 libsn100u_fw.so）；不处理 clkreq
- 难度中；待设备在线后跑 `out/probe_fp_nfc.sh` 确认

### 续15：摄像头调研完成（设备仍离线，纯静态取证）

**5 个摄像头型号（来自 vendor `gauguin-camera-sensor-mtp.dtsi` + vendor 镜像 /lib64/camera/ 模组库）**：
| cell-index | 用途 | Sensor | CSIPHY | CCI | MCLK/RESET |
|---|---|---|---|---|---|
| 0 | 后置主摄 108MP | Samsung S5KHM2 | csiphy2 | cci0 master0 | gpio29 / gpio34 |
| 3 | 后置超广 8MP | OmniVision OV8856 | csiphy3 | cci1 master0 | gpio31 / gpio36 |
| 4 | 后置微距 2MP（小摄像头） | SK Hynix Hi259 | csiphy0 | cci0 master0 | gpio30 / gpio35 |
| 1 | 后置景深 2MP | OmniVision OV02B1B | csiphy0 | cci0 master1 | gpio33 / gpio38 |
| 2 | 前置 16MP | OmniVision OV16A1Q | csiphy1 | cci1 master0 | gpio32 / gpio37 |
供电：PM8008 LDO（L1P-L7P）+ 3 个 GPIO 稳压器；PM8008 在 i2c10@0x8（=aw8624 同总线不同地址），reset gpio58 / irq gpio59。

**mainline 现状**：
- camcc-sm6350 驱动已内建 `CONFIG_SM_CAMCC_6350=y`，sm6350.dtsi 有 camcc 节点
- camss 驱动支持 sm6350（`qcom,sm6350-camss`，4 CSIPHY/4 CSID/3 VFE+1 lite），但 `CONFIG_VIDEO_QCOM_CAMSS=m` 且 rootfs 无 /lib/modules → 不可用；**7.3.7 sm6350.dtsi 缺 camss 节点**（fork-7.2 有，可参考）
- cci0/cci1 在 sm6350.dtsi 里 status=disabled；i2c、PM8008、mclk pinctrl 等基础件都在
- sensor 驱动：**只有 OV8856 有主线驱动**（且 `CONFIG_VIDEO_OV8856` 未开）；Hi259 / OV02B1B / OV16A1Q / S5KHM2 无
- 关键坑：V4L2 async notifier 要求 DT 中列出的所有 sensor 都 probe 成功才 complete → **DT 里写了坏的 sensor 会导致整个摄像头子系统不可用**。需改 camss（bound 即建 link）或 DT 只列可用 sensor

**落地顺序**：A) 内核 config 把 MEDIA/VIDEO/CAMSS/OV8856 等改 =y 并重新打包（现有 build 脚本需加）→ B) 补 camss 节点 + cci + PM8008 + 时钟 + OV8856 节点 → C) 实机验证 OV8856 出图并列 dmesg 确认坏 sensor → D) 写 Hi259/OV02B1B 驱动实现小摄像头单拍 → E) 自动切换（改 camss + 用户态回退）→ F) v4l-utils/debayer 工具链

**设备状态**：仍离线，摄像头运行状态（dmesg/device-tree 实际内容/哪些 sensor 坏）待上线后补测（脚本 out/probe_cam1.sh）。摄像头 agent 产出 `CAMERA_RESEARCH_LOG.md`、`out/gauguin-camera-sensor-mtp.dtsi` 等。

### 续16：剩余硬件盘点完成（设备仍离线，静态+历史证据）

**★ 重大发现（可能改变声音调试方向）**：vendor DTS 显示听筒/扬声器不是 WCD9370 EAR，而是 **两块 CS35L41 smart PA**：
- `cs35l41@40` = Speaker（外放），`cs35l41@41` = Receiver（听筒），挂 **i2c7**，reset gpio47，irq gpio12/48；走 MI2S2/TDM（gpio72/73/74/60，`qcom,tert-mi2s-gpios`）
- mainline `.config` 里 `SND_SOC_CS35L41_I2C`/`_SPI` 未编入；gauguin DTS 无 cs35l41 / mi2s2 节点
- → 之前用 WCD9370 的 EAR/RDAC 调"听筒"可能压根没接到听筒上。WCD9370 管的是 3.5mm 耳机 + 麦克风；外放/听筒是 CS35L41 + I2S/TDM 另一条路。
- 已把此发现转给正在跑的声音调研 agent 核实。

**其他关键缺口（按优先级）**：
1. 音频播放（WCD9370 无声）— 继续
2. 扬声器/听筒 CS35L41×2 — 完全未适配（中高）
3. 麦克风/录音（WCD9370 TX + DMIC）— DTS 已建未验证
4. 通话 — QMI Voice Dial 返回 InvalidArgument，VoLTE/IMS 栈缺失，CS 需 2G/3G 卡（很高）
5. NFC（SN100U）— 无驱动无配置（高）
6. 摄像头 5 摄 — 全链路未适配（很高）
7. 指纹 — 无驱动（很高）
8. Type-C/PD/自动 OTG — `TYPEC_QCOM_PMIC=y`、`pm7250b.dtsi:54 typec` disabled，未启用（中）
9. LED flash/手电筒（PM6150L双LED）— 驱动已在树内，只缺启用节点（低）
10. 红外发射（spi9 ir-spi-led）— 未开 RC_CORE/IR_SPI（低）
11. 距感 ADUX1050 — SSC 初始化失败（中）
12. 陀螺仪 ICM4x6xx — 已有 SSC 配置，未验证（低）
13. 充电+电量计 — **实际未落地**：只有 PM7250B OTG 5V + 自写电压查表 battery；无 bq25970/smb1396/qpnp-smb5/qg 节点或驱动（高）
14. GNSS — modem 有 LOC 服务，缺 gpsd/MM 配置测试（中）
15. 双 SIM — 只测单卡（中）
16. PMIC 温度/热管理（中低）
17. RTC — DTS 无 rtc（未确认）
18. 霍尔/FM — 下游 DTS/vsens 均无线索，与规格表矛盾（未确认）
19. 蓝牙 aptX（用户态）
20. 已确认正常：GPU、显示/触摸（息屏唤醒有隐患）、WiFi、蓝牙 hci0、移动数据 5G、SD 卡、USB OTG（手动）、加速度计/指南针/光感、震动 AW8624、音量/电源键

---

## 续17（2026-12-19 12:5x）用户反馈："把设备放一段时间不管之后就会出现按按键只亮背光"

### 现象与日志
设备在线（#113）时 dmesg 大量：
`dpu error]vblank timeout` / `wait for commit done returned -110` / `enc35 frame done timeout`（126 次）
完整时序（dmesg 时间戳）：
- 2s 启动面板 prepare 正常（power mode 0x9c）
- 401s 空闲熄屏：`panel unprepare: enter` → `after-off 0x08` → `DSI post_disable: kept on, skip`
- 1302s suspend entry (s2idle) → exit → `DSI pre_enable: kept on, skip` → `panel prepare` →
  `dsi_cmds2buf_tx: cmd dma tx failed ... ret=-110` → `Failed to initialize panel: -110` → DPU 报错刷屏

### 根因
12-13 为修「熄屏再亮 DCS 失效黑屏」加的 hack `gauguin_dsi_kept_on`（dsi_manager.c：post_disable 直接 return 并置标志；pre_enable 见标志直接 return）。
- 普通熄屏/亮屏 OK（画面恢复已验证过）
- 但 **s2idle 挂起后 DSI 控制器状态被复位，resume 时 pre_enable 仍被 skip** → 未重新 power_on/host enable → panel DCS 命令超时 -110 → 黑屏只亮背光。

### 修复 v1（#114，boot-apps50-keptres.img，sha256 1100c55a...）
- `dsi_manager.c`：增加 `msm_dsi_manager_reset_kept_on()`（清 kept_on 并 pr_info）
- `dsi.h`：声明
- `msm_kms.c`：`msm_kms_pm_complete()` 在 `drm_mode_config_helper_resume(ddev)` 前调用 reset
- 备份 `dsi_manager.c.bak-keptres` / `dsi.h.bak-keptres` / `msm_kms.c.bak-keptres`；补丁 `out/patch_dsi_kept_reset.py`
- 编译 12:53 → 刷机重启 `7.3.7 #114 SMP PREEMPT Sat Dec 19 12:53:03`

### #114 测试（pm_test=devices 模拟 suspend，脚本 out/susp_test.sh）
- `gauguin dsi keep on v1: reset kept_on for resume` ✓
- `msm_dsi_phy: DSI PHY enable` ✓（pre_enable 完整执行了）
- 但出现 `Unbalanced enable for IRQ 161` WARNING（因为 post_disable 被 hack 跳过没 disable_irq）
- **仍然** `dsi_cmds2buf_tx: cmd dma tx failed ... ret=-110` → panel 初始化失败 → DPU 报错
- 测试后设备 SSH 超时（ping 通、sshd 无响应），串口可用。

### 修复 v2（#115，编译 12:59，待刷）
分析：`msm_dsi_host_disable()` 里有 `dsi_sw_reset(msm_host)`，注释说明「禁用 INTF 后 video engine 不会停，cmd engine 会被阻塞，需要 reset 才能发 off cmd」。
hack 跳过 post_disable → 没走这段 sw reset → resume 后 video engine 仍占着 → DCS 超时。
补丁 `out/patch_dsi_swreset.py`：
- `dsi_manager.c` 加 `gauguin_dsi_need_sw_reset` 标志（reset_kept_on 里置位）
- `dsi_mgr_bridge_pre_enable` 里在 `msm_dsi_host_enable(host)` 之前，若标志置位则调用 `msm_dsi_host_disable(host)`（做 op_mode_config(false) + dsi_sw_reset）并打印 "sw reset before enable"
- 备份 `dsi_manager.c.bak-swreset`

设备重启后已刷入并等待验证。

### 续17-b：#114 → #116 三次迭代 + 临时规避

**#114**（boot-apps50-keptres.img）结果：reset kept_on 生效，resume 完整执行 pre_enable（DSI PHY enable），但无 PLL vco_prepare/PLL locked 日志 → DCS 仍 -110 timeout；另有 `Unbalanced enable for IRQ 161` warning。

**#115**（boot-apps51-swreset.img）：在 pre_enable 里 enable 之前加 `msm_dsi_host_disable(host)`（含 dsi_sw_reset）。结果：`sw reset before enable` 执行，但 DCS 仍 -110 timeout。

**#116**（boot-apps52-reoff.img，sha256 f8adc67a...）：分析发现 hack 跳过 post_disable 的 power_off → DSI 时钟/PLL 引用计数未归零 → resume 时 clk_prepare 不会触发 PLL 重新锁定。
补丁 `out/patch_dsi_reoff.py`（备份 dsi_manager.c.bak-reoff）：resume 后首次 pre_enable 先 `dsi_mgr_bridge_power_off(bridge)` 完整关一次 host+PHY，再走正常 power_on。
结果（pm_test=devices 模拟 suspend）：
```
full power_off before re-enable
DSI PHY enable: bitclk=860427832 escclk=19200000
PLL vco_prepare: current_rate=1720855517
DSI PLL(0) locked, status=0x00000011
panel prepare: attempt 1 → reset gpio level=0
msm_dsi_host_cmd_rx:Invalid response cmd
panel still asleep (pm=0x00), retry  (x3)
dsi_err_worker: status=4  (DSI_ERR_STATE_FIFO)
```
→ PLL 重新锁定、DCS 命令能发出去（不再 -110），但 panel 无应答（Invalid response cmd / pm=0x00）。
对比启动日志：启动时 `PLL vco_prepare` 连续发生 **4 次**（4 个 DSI 时钟 consumer），resume 时只发生 **1 次** → 可能有 DSI 时钟 prepare 计数未完全回到初始状态，是个待查点。
另：每次 pm_test suspend 后 SSH 会超时（banner exchange），但串口 shell 还能用（`reboot -f` 可恢复）；这是独立问题。

**临时规避（已部署到设备）**：
- `/etc/systemd/sleep.conf.d/no-suspend.conf`：AllowSuspend/AllowHibernation/AllowHybridSleep/AllowSuspendThenHibernate=no
- `systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target`
- 效果：系统不再进入 s2idle，屏幕由 Phosh 正常 DPMS 熄灭 → 按按键走的是已验证正常的「熄屏→亮屏」路径（hack kept_on 生效，after-init 0x9c）。

**设备状态**：已恢复在线（#116），等待用户观察临时规避效果；resume 修复待续（panel 应答无效问题）。

---

## 续18（2026-12-19 13:2x~13:4x）用户确认显示规避正常，要求继续推进声音/麦克风/通话/指纹/NFC/摄像头/剩余硬件

### 声音（重大突破）
声音调研 agent 完成（out/hp_probe*.log，脚本 out/hp_probe2.sh）。核心结论：
1. **听筒/外放 = CS35L41 ×2**（i2c7，reset gpio47，irq 12/48，TERT MI2S/TDM）——确认不是 WCD9370 EAR，**WCD9370 只带 3.5mm 耳机 HPH + 麦克风**。之前用 EAR 测听筒必然无声。
2. 逐项排除后找到**唯一明确的 mainline/vendor 差异**：
   vendor `wcd937x.c` 使能 HPHL/HPHR/EAR PA 时写 `WCD937X_DIGITAL_PDM_WD_CTL0/1 = 0x17/0x13`，
   mainline 只写 `0x07/0x03`（**漏了 bit4 0x10**）。实测 mainline 下 0x3465=0x03、0x3466=0x03。
   （vendor 的 wcd938x 也是 0x07/0x03，说明 mainline wcd937x 照抄了 wcd938x，漏了 WCD9370 特有 bit4）
3. 补丁 `out/patch_audio_pdmwd.py`（备份 wcd937x.c.bak-pdmwd）：6 处
   `0x07,0x03 → 0x17,0x13`、`0x07,0x00 → 0x17,0x00`（HPHL/HPHR/EAR 使能与关闭）。
4. 内核 #118（boot-apps54-pdmwd.img，sha256 64ed380f...）验证：
   - 播 HPH（CLS_H_ULP）时 `0x3465=0x13`、`0x3466=0x13` ✓（bit4 已生效）
   - 其他：`3008=cf 3009=f8 30d3/30d6=b4 344e=0c`、master `0x1124=0x3000003`、slave `120/130=3` 全部正常
   - 等待用户听感确认

### NFC（有实质进展）
- 修改 `arch/.../sm7225-xiaomi-gauguin.dts` 加 `&i2c8`（gpio19/20）+ `nfc@28`：
  `compatible = "nxp,nxp-nci-i2c"`、`interrupts = <9 IRQ_TYPE_LEVEL_HIGH>`（gpio9）、`enable-gpios = <&tlmm 6>`、`firmware-gpios = <&tlmm 8>`（clkreq gpio7 未接）
- 修改 `scripts/build-gauguin.sh` 加 `--enable NFC --enable NFC_NCI --enable NFC_NXP_NCI --enable NFC_NXP_NCI_I2C`
- 备份：dts.bak-nfc / build-gauguin.sh.bak-nfc；补丁 `out/patch_nfc.py`
- 内核 #117（boot-apps53-nfc.img，sha256 a853b819...）生效：
  - `CONFIG_NFC/NFC_NCI/NFC_NXP_NCI/NFC_NXP_NCI_I2C = y` 全内建
  - `/sys/class/nfc/nfc0` 已注册（i2c-0 0x28，`nxp-nci_i2c` 驱动），`rfkill1 (nfc0)` 未阻塞
  - 用户态无 neard（apt 无候选），i2c-tools 有候选但未装
- 设备上 i2c8 节点在 mainline 的编号变成 i2c-0

### 麦克风/通话
- 重新启动调研 agent（之前被 kill），仍在跑，等结果。

### 当前内核
#118 = #116（显示 suspend 修复）+ NFC (#117) + PDM_WD bit4 (#118)。
设备上 kernel 镜像：/root/boot-apps54-pdmwd.img。禁用了系统挂起（sleep.conf.d + mask sleep.target）。

### 续19：麦克风/通话调研完成（agent 报告要点）

**0x10325 error=0x2 根因**：`ADM_CMD_MATRIX_MAP_ROUTINGS_V5` 返回 `ADSP_EBADPARAM`。
q6routing 每个 FE session 只有一个 `port_id`（sessions[0] 同时被 RX mixer 和 TX mixer 写）。
开机 asound.state 恢复 RX mixer on → sessions[0].port_id=RX_CODEC_DMA_RX_0(113)；
采集时 TX mixer 又写同一个 session → 用 RX 端口做 TX live-rec → DSP 报 EBADPARAM。
且 q6routing.c:445 忽略 q6adm_matrix_map 返回值 → prepare 假成功 → arecord 最终 EIO。
实机复现脚本 out/tx_repro_rxlast.sh（先 TX 再 RX mixer → 精确报错）。

**TX 还有第二层问题**：
- 主线 DTS 的 audio-routing 完全缺 TX 项（AMIC→MIC BIAS、TX SWR_ADC→ADC_OUTPUT）→ 实测 MIC BIAS2/3 Off
- `wcd937x_tx` 的 `qcom,tx-port-mapping = <1 1 2 3>` 写错（应为 `<2 2 3 4>`）→ SWR2 port1 pcfg 全 0xff → `Bus clash detected`
- swr2 hstart/hstop/word-length 全 0xff + mainline 不计算 → HCTRL=0
- 用户态必须设 `ADC2 Switch=1`（wcd937x SWR port 开关），否则 active_ports=0，SWR2 不编程
- 小 bug：wcd937x-sdw.c ADC3/MBHC ch_mask 写错（ADC3 应为 BIT(1)）；q6afe.c 缺 else active_channels_mask

**P0 修 DTS**：
1. audio-routing 追加 "AMIC1","MIC BIAS1" 等 9 条（来自 vendor gauguin-audio-overlay.dtsi:44-60）
2. `qcom,tx-port-mapping = <2 2 3 4>`
3. swr2 port2 的 hstart/hstop/word-length 或 qcom.c 兜底
4. 可选：加 mm2-dai-link（MultiMedia2）规避 session 冲突

**P1 q6routing 修复**：session port_id 按方向拆分（port_id[2]）、检查 matrix_map 返回值等

**通话可行性结论**：主线**不能**做原生蜂窝语音（CS/VoLTE）——内核无 q6voice/CVS/CVP/MVM/VS 语音栈（vendor q6voice.c 1 万行 + msm-pcm-voice 等），无 VOICE_AFE 端口/incall PCM。
Modem 数据/控制面正常（mmcli voice-status 可用）。短期替代只能是数据通道 VoIP；移植语音栈工作量数千~万行。

### 续20：麦克风 TX 录音调试 + 声音 RX 连带排查（2026-12-19 14:00~15:40，内核 #120~#132）

**#121 boot-apps57-dbgswr**（out/patch_dbg_swr2.py）：qcom.c/wcd937x-sdw.c 加调试日志（SPA/SWRPE/SWRCMP/WCDHWP）。
- 确认 TX 走完整 sdw_prepare/enable；EN_CHAN 曾置 0x3000101。
- bus clash 根因之一：ADC3 Switch 默认 on（asound.state）→ ch_mask=3 (2ch) + port2 HCTRL=0x10(master)/0(slave) → clash。
- 关 ADC3（ch_mask=1）无 clash，但 arecord 仍 EIO。strace：READI_FRAMES=-1 EIO = ALSA wait_for_avail 超时（ADSP 无数据）。

**#122 boot-apps58-dapmdbg**（out/patch_dapm_dbg.py）：wcd937x DAPM 事件加 WCDFX 日志。
- 证明录音期间 DAPM 上电正常（MIC BIAS3→ADC2 REQ→ADC2_MIXER→ADC2，ev=1/2），~0.2s 后因 EIO 下电（ev=8）。

**上游参考对比**（sm8250-mtp / qcm6490-idp / kodiak.dtsi / vendor 4.19）：
- 上游 swr2 pconfig hstart/hstop/word-length 全 0xff；sm8250-mtp `qcom,tx-port-mapping = <2 3 4 5>`。
- qcm6490-idp wcd937x：`qcom,tx-port-mapping = <1 1 2 3>`（注释：TX Port2(ADC2,3)<=>SWR Port2）、`"TX SWR_ADC1","ADC2_OUTPUT"`；
  kodiak swr1(TX) pconfig port1={si=1,o1=1,wl=0xff,lane=0}, port2={si=3,o1=0,wl=0,lane=1}, port3={si=3,o1=2,lane=0}。
- vendor bengal tx_frame_params_default：si=3、o1=1/2、hstart/hstop=0xFF（→ vendor 写主控 HCTRL=0xF0，不写 slave）。
- vendor swrm_switch_frame_shape 48k 模式：50 rows × 2 cols（ssp=(bus*2)/(50*2*4000)=48）；
  但 vendor 的 swrm_slvdev_datapath_control（WCD 数据通路上电）把帧写成 **row=48(ROW=0) / col=16(COL=7) / SSP_PERIOD=0**，值 0x7。

**#123 boot-apps59-txmap3**（out/patch_tx_map3.py）：tx-port-mapping=<2 3 4 5> + swr2 全 0xff。
- 2ch bus clash 消失、EN_CHAN=0x3000001、但 EIO。周期轮询（out/tx_poll3.sh）：enable 后 master/slave CHANNELEN=3，HCTRL=0，offset1=0/offset2=0；仍有 underflow。

**#124 boot-apps60-txlane**（out/patch_tx_lane0.py）：lane port3 1→0。hw_params 出现 bus clash、无 underflow、仍 EIO → 回退。

**发现 wireplumber 每 ~5s 打开 controlC0/探测录音**（周期 underflow 噪声）；测试时 kill -STOP pipewire/wireplumber/pipewire-pulse 暂停（out/tx_clean_test.sh）。

**#125 boot-apps61-txhctrl**（out/patch_tx_hctrl.py）：port3 o1=1、hstart=0/hstop=15（master HCTRL=0xF0）+ slave 手工写 HCTRL=0x0f。
- 狂刷 bus clash（Reached MAX_RETRY on alert read）→ HCTRL=0xF0 且 slave 也写时冲突；仍 EIO。

**#126 boot-apps62-txup**（out/patch_tx_upstream.py）：tx-port-mapping=<1 2 3 4> + swr2 恢复 upstream + 去掉 slave HCTRL 写入。port2+HCTRL=0 仍有 bus clash。

**#127 boot-apps63-txref**（out/patch_tx_ref.py，重大对齐 qcm6490-idp/kodiak）：
- swr2 port1: si=1,o1=1,o2=0,lane=0,hstart/hstop/wl=0xff；
- `qcom,tx-port-mapping = <1 1 2 3>`（slave port2→master port1）；
- audio-routing：`"TX SWR_ADC0","ADC1_OUTPUT"`、`"TX SWR_ADC1","ADC2_OUTPUT"`（删除 ADC2→SWR_ADC2/ADC3 两条）；
- 去掉 wcd937x-sdw.c hw_params 的 CHANNELEN 双写补丁；
- sm8250.c be_hw_params_fixup 不再强制 channels=2（允许 1ch 捕获）。
- 结果：无 clash、无 underflow；master port1 EN_CHAN=0x3000101；仍 EIO。

**#128 boot-apps64-q6dbg**（out/patch_q6afe_dbg.py）：
- 修 q6afe.c `q6afe_cdc_dma_port_prepare` 缺 else（cfg->active_channels_mask 非 0 时 dma_cfg->active_channels_mask 未赋值=0）；
- 加 Q6DMA/Q6PREP 日志：Q6DMA hw id=120 ch=2 mask=0、Q6DMA prep id=0xb037 dma=0x3、Q6PREP id=120 start_rc=0（AFE 端口启动正常）。
- txmacro 寄存器 diff（录音中 vs idle）：仅 0x480(TX1_TX_PATH_CTL)=0x24（48k+CLK_EN）、0x484=0x50 变化；
  录音中 txmacro: 0x000/4/8=1、0x0a4=0x0c、0x0c0-cc=0x0e、0x0d0/d4=0、0x108=2（SMIC MUX1→ADC1）、0x10c=1。时钟 lpass-tx-mclk/TX_CORE_MCLK/NPL/fsgen 均已投票。

**#129 boot-apps65-q6log**（out/patch_q6log.py）：
- q6asm-dai event_handler(pr_info Q6EV opcode)、trigger(Q6TRIG)、q6routing open/matrix、txmacro enable_dec(TXMDEC)；DTS `<&swr2 1>`→`<&swr2 0>`（对齐 sm8250-mtp）。
- 结果：Q6RT open port=120 path=2(LIVE_REC) rate=48000 ch=2 bits=16；Q6RT matrix ret=250（=wait_event_timeout 剩余 jiffies，成功）；
  Q6TRIG cmd=1 → Q6EV 0x1008=CMD_RUN_DONE；之后 0.18s **无 0x100a DATA_READ_DONE**；
  EIO 后 trigger STOP → 才吐出 8 个 0x100a + 0x1004 CLOSE_DONE。→ ADSP capture 流 RUN 了但没有数据源。
- 对比 RX 播放（#131 测）：aplay state RUNNING、hw_ptr 推进、Q6EV 0x1009 DATA_WRITE_DONE 每 ~130ms 稳定回调 → ADSP 播放流正常消费数据（RX 无声问题在 ADSP 下游 SWR/codec/模拟级）。

**#130 boot-apps66-cols2**（out/patch_tx_cols2.py）：swrm_v1_5_data.default_cols 16→2（按 vendor switch_frame_shape 48k 模式 50x2/ssp=48）。
- boot 日志 SWR-FRAME init row=50 col=2 ssp=48 val=0x2f0008；仍 EIO，无 DATA_READ_DONE；出现一次 Parity error detected。

**#131 boot-apps67-hctrlf0**（out/patch_hctrl_f0.py）：qcom_swrm_compute_params 中 pcfg hstart/hstop 为 INVALID 时把 master transport hstart/hstop 设 INVALID → qcom_swrm_transport_params 走 else 写 HCTRL=0xF0（vendor 默认；上游因 params 初值 0 误写 0x00）。
- 结果：无 parity/clash；RX 播放正常（见上）；TX 仍 EIO（同 #129：RUN_DONE 后无 READ_DONE，STOP 后 flush 8 个 READ_DONE）。
- 结论：TX 缺的是 AFE port 0xB037 的硬件输入（txmacro AIF 无数据）；SWR 帧/配置或 WCD9370 TX 发送仍有问题。

**#132（编译中，out/patch_frame48.py）**：按 vendor `swrm_slvdev_datapath_control` 的 WCD 帧：
- swrm_v1_5_data：default_rows=48、default_cols=16；
- `qcom_swrm_ssp_period()` 直接返回 1（SSP_PERIOD 字段写 0，即 FRAME_CTRL val=0x7）。

**关键文件/脚本**：out/tx_log_test.sh、out/tx_rx_test131.sh、out/tx_ref_test.sh、out/tx_poll3.sh、out/tx_poll4.sh、out/txmacro_diff.sh、out/tx_clk.sh、out/tx_live3.sh、out/tx_clean_test.sh。
**内核树改动累计**（7.3.7）：qcom.c（ssp/frame/hctrl/调试日志）、wcd937x.c（PDM_WD 等+WCDFX 日志）、wcd937x-sdw.c（ADC3 bit + WCDHWP 日志，CHANNELEN/HCTRL 补丁已移除）、sm8250.c（fixup 不强制 2ch）、q6afe.c（cdc_dma prepare else）、q6afe-dai.c（日志）、q6asm-dai.c（Q6EV/Q6TRIG 日志）、q6routing.c（Q6RT 日志）、lpass-tx-macro.c（TXMDEC 日志）、DTS（tx-port-mapping、audio-routing、swr2 pconfig、swr2 dai 0）。
**提醒**：设备 /tmp 重启即清空；测试前 kill -STOP wireplumber/pipewire/pipewire-pulse 以免其周期探测干扰。


### 续21：#132~#137 与 RX 侧确认（2026-12-19 15:40~16:05）

- #132 boot-apps68-frame48（out/patch_frame48.py）：v1.5 data 改 rows=48/cols=16、ssp_period 返回 1（SSP_PERIOD 字段 0）→ boot SWR-FRAME val=0x7；RX 播放 ADSP 正常（DATA_WRITE_DONE），TX 仍 EIO。
- #133 boot-apps69-row50（out/patch_row50.py）：rows 回 50（50/16/ssp0，对齐 kodiak upstream）→ TX 仍 EIO；ADC1 单声道（TX SMIC MUX1=ADC0、ADC1 通路）也 EIO。
- #134 boot-apps70-dinport2（out/patch_swr_din_port2.py）：尝试硬件真实端口数 din=6/dout=1（DTS 数组仍 5 项 → swr2 probe 失败 → 声卡未注册，无 card0）。
- #135 boot-apps71-dinport2b（out/patch_din_fix.py）：din/dout 回 5/0，保留 tx-port-mapping=<2 2 3 4>（slave port2→master port2，即 DIN 端口 1 假设）、pconfig 恢复上游默认（port2: si=1,o1=1,o2=0,lane=0）、swr2 dai 0→1 → TX 仍 EIO。
- #136 boot-apps72-resync（out/patch_swr_resync.py）：在 wcd937x `wcd937x_tx_swr_ctrl` PRE_PMU 加 slave 端口 CHANNELEN 双 bank 重写（模拟 vendor swr_slvdev_datapath_control）→ 仍 EIO（WCDFX resync 日志出现）。
- #137 boot-apps73-hctrl0（out/patch_hctrl0.py）：撤销 HCTRL=0xF0 补丁（回 upstream 0x00）→ TX 仍 EIO。
- 用户已插耳机；#137 上跑 hp_full.sh 播放 30 秒 440Hz：aplay RUNNING/hw_ptr 推进、codec 3008=cf 上电、ADSP DATA_WRITE_DONE 正常；**用户反馈"刚开始的时候有一下，但也可能是没插好的杂音"→ RX 播放仍无声**。
- 结论：TX 数据未从 WCD9370 经 SWR 到 AFE（ASM RUN_DONE 后无 DATA_READ_DONE）；RX 播放 ADSP 正常但耳机无声。下一步：核查 WCD9370 TX/RX 寄存器上电序列与 vendor 差异、txmacro AIF 输出、SWR1 的 hstart/hstop 0xb8 等。
- 关键工具：tx_log_test.sh（2ch + Q6EV/SWRPE 日志）、tx_adc1_test.sh、tx_rx_test131.sh、hp_full.sh（耳机放 30s 440Hz）；测试前 kill -STOP wireplumber/pipewire/pipewire-pulse。


### 续22：RX 无声根因排查（2026-12-19 16:05 起）

- 用户反馈：hp_full.sh 播 440Hz 时「刚开始的时候有一下，但也可能是没插好的杂音」→ 耳机仍无声。
- 播放中寄存器抓取（保存 out/rxdiag/：wcd/rxmacro/swr1/slv 的 idle 与 play）：
  - WCD9370 play 变化：3008 ANA_RX_SUPPLIES=cf、3009 ANA_HPH=f8、300a ANA_EAR=80、300b=82、3098=1c、30a4=4a、30a8=8f、30af=b0、3133/3136 RDAC_HD2=82、3408 ANA_CLK=03、3409 DIG_CLK=6b、3465/3466 PDM_WD_CTL=13、346c INTR_MASK_1=9f、346f INTR_STATUS_1=60（HPHL/HPHR PDM watchdog 触发→PDM 输入未活动）；30d3/30d6 HPH_L/R_EN=b4、3008/3009/3408/3409 等上电序列与 vendor 一致。
  - rxmacro play 变化：0x03c=0x80、0x200=1、0x400/0x480 RX_PATH_CTL=0x24、0x408=0x67、0x40c/0x48c=0x8f、0x440/0x4c0 DSM_CTL=0x09 → RX0/RX1/DSM 已上电。
  - SWR1 master：0x1124=0x3000003（port1 EN_CHAN=0x3）、0x1224=0x100001f（port2 ch0）；SWRTP 日志 port1 HCTRL=0xb8(port2=0x63)；slave DP1 CHANNELEN(0x120)=0x3、DP2(0x220)=0x1 已使能（Bank0）；slave 端口参数均写入。
  - 播放期 SWR1 有 4 次 "SWR read FIFO underflow"（起播与停播瞬间各 4 次，中途无）；ADSP 正常（Q6EV 0x1009 每~130ms）。
- **重大发现（对照 vendor + mainline kodiak/qcm6490-idp[wcd9370]）**：
  - vendor gauguin overlay：swr1 port mapping HPH_L/HPH_R→port1、CLSH→port2（与本机 DTS 一致）；vendor `kona-port-config.h` rx_frame_params_default：port1 {si=3,o1=0,o2=0,hstart=0xFF,hstop=0xFF,wl=1,...}（hstart/hstop 无效→master HCTRL 写默认 0xF0 全窗口），port2 {si=31,hstart=3,hstop=6,wl=7,...}。
  - mainline kodiak.dtsi swr0（wcd9370 参考）：ports-hstart=<0xff 0x03 0xff 0xff 0xff>、ports-hstop=<0xff 0x06 ...>（port1 无效）；sm8250.dtsi 同为 0xff。
  - 本机 DTS 历史上把 swr1 port1 hstart/hstop 改成 0x08/0x0b → **HCTRL 写成 0xb8（窗口仅 slot8..11），与 vendor/kodiak 的 0xF0（全窗口 0..15）不符，最可能是 RX 无声根因**。
  - #137 已撤销 F0 补丁；mainline qcom.c 在 pcfg INVALID 时因 transport_params 初值 0 会误写 HCTRL=0x00（除非 F0 补丁在）→ 必须同时恢复 F0 补丁。
- 修复（#138，out/patch_rx_hstart.py + 重跑 out/patch_hctrl_f0.py）：DTS swr1 port1 hstart/hstop 恢复 0xff/0xff；qcom.c 恢复 INVALID→HCTRL=0xF0 补丁。编译刷机后重测 RX 播放。

### 续23：#138 结果、FP4 参考调研、#139 SSP period 修复（2026-12-19 16:05~16:40）

- #138 boot-apps74-rxhctrl：DTS swr1 port1 hstart/hstop 0x08/0x0b → 0xff/0xff（对齐 kodiak.dtsi 与 vendor rx_frame_params_default），恢复 qcom.c INVALID→HCTRL=0xF0 补丁。dmesg 确认 port1 HCTRL=0xf0、port2=0x63。跑 hp_full.sh 30s 440Hz：用户反馈「没声音」。播放中 346f INTR_STATUS_1 仍 =0x60（HPHL/HPHR PDM watchdog 触发）→ PDM 数据未流动。
- 用户提示参考 Fairphone 4（wiki.nura.eco）。调研：本地 fork-7.2（sm6350-mainline fork）的 sm7225-fairphone-fp4.dts 声卡仅 MultiMedia1/USB/QUINARY_MI2S_RX + aw882xx 功放，UCM 只有 QUIN_MI2S_RX；sm6350.dtsi 无 wcd/swr 节点，fork 驱动为标准 wcd937x/938x。结论：FP4 未启用 WCD SWR 音频，参考价值有限；同 codec 官方参考是 qcm6490-idp（wcd9370-codec + kodiak.dtsi）。
- 播放时寄存器（out/rxdiag/ 与后续 dump）：rxmacro 0x400/0x480 RX_PATH_CTL=0x24、0x440/0x4c0 DSM_CTL=0x09、0x408=0x67、0x40c/0x48c=0x8f、0x03c=0x80、0x200=1、0x108 SWR_CONTROL=1；WCD9370 340d-340f RXx_CTL=0xbc、3408=0x0b、3409=0xfb、3008=cf、3009=f8；clk_summary：lpass-rx-mclk/tx-mclk=9.6MHz，LPASS_CLK_ID_TX_CORE_MCLK/NPL=19.2MHz 已 enable（rxmacro 也用 TX_CORE_MCLK///NPL，与 sm8250.dtsi 一致；LPASS_CLK_ID_RX_CORE_MCLK count=0）。
- 新发现（vendor swr-mstr-ctrl.c 对照）：
  - vendor swrm_slvdev_datapath_control(enable) 写 FRAME_CTRL：row=50、col=16（bus_clk 非 LP 时），**ssp_period = (bus_clk*2)/(row*col*frame_sync=4000) = 6 → SSP_PERIOD 字段写 5**，bus_clk_div_factor=0；RX master 还有 qcom,disable-div2-clk-switch=1（不写 HOST_CLK_DIV2_CTL）。
  - mainline 上游 & 本机历史补丁：qcom_swrm_init 从不写 SSP 字段（0）/#132 起硬编码 qcom_swrm_ssp_period() return 1 → FRAME_CTRL val=0x0f（50x16, SSP=0）。与 vendor 的 0x0005000f 差 SSP 字段。
  - vendor 宏确认：SWR_ROW_48=0/ROW_50=1/ROW_64=3、SWR_MAX_COL=7（=16 列），与 mainline sdw_rows/cols 索引一致。
- #139 boot-apps75-ssp6（out/patch_ssp6.py）：qcom_swrm_ssp_period() 改为 vendor 公式（9600000*2/(row*col*4000)=6）。编译刷机测试 RX/TX。

### 续24：#139 SSP=6 结果与回滚（2026-12-19 16:40~16:45）

- #139 boot-apps75-ssp6：qcom_swrm_ssp_period() 改为 vendor 公式 → FRAME_CTRL val=0x5000f（row=50 col=16 ssp=6，dmesg SWR-FRAME 确认），slave 枚举成功，但开机时 sdw:3:0(TX slave) 报 Bus clash/Parity。
- hp139.sh 播放 30s 440Hz：用户反馈「没声音」；播放中 346f 仍 =0x60（PDM watchdog）；dmesg 显示 30 秒期间正常 0x1009？实际 dmesg 记录显示 218.479 启动成功（Q6PREP rc=0）→ 219.085 Q6TRIG 0（0.6s 就 STOP）。
- rx_testC（干净状态 + NORMAL_DSM_OUT + CLS_H_NORMAL 组合）：aplay 报 pcm_write EIO（0.6 秒内），Q6EV 0x1009 只 4 次 → **#139(ssp=6) 让 RX 播放也退化成 TX 一样的 EIO**；因此 testB/testC 的 EIO 是 #139 导致，NORMAL 组合在 #138 配置下还没真正测过。
- DTS 寄存器观察：#138 起用户态设置了 ULP/CLSH_DSM_OUT；rxmacro 0x408=0x67(bit1 HPH_L_EAR_SEL + CLSH_DSM_OUT)、0x488=0x65(CLSH_DSM_OUT)、0x440/0x4c0=0x09(DSM enable)、0x400/0x480=0x24(CLK_EN+PCM_RATE48k)、0x404/0x484=0x48、0x418/0x498=4、0x41c/0x49c=0x7e、0x108=1；regulator L11A/L14A=1800mV、BOB=3000mV；346f=0x60 仅在播放（PA 上电）期间出现，停播后 0x00。
- #140：回滚 qcom_swrm_ssp_period() 回 return 1（即 #138 的 SWR 配置），验证 NORMAL_DSM_OUT + CLS_H_NORMAL 组合（ULP 组合在 #138 上已确认能持续 RUNNING 30s 但无声）。

### 续25：#140 回滚与组合验证、sm8250-mtp 对照（2026-12-19 16:43~16:55）

- #140 boot-apps76-sspback：回滚 ssp=6（qcom_swrm_ssp_period 回 return 1，= #138 SWR 配置）。
- #140 上 rx_testC（NORMAL_DSM_OUT + CLS_H_NORMAL）：WCD9370 未上电（3008=00/3009=0c），aplay pcm_write EIO —— DAPM 路径在 NORMAL 组合下不导通（HPHL_OUT 只在 CLSH_DSM_OUT 通），此组合不可行。
- 回到 ULP 组合（CLS_H_ULP + CLSH_DSM_OUT）并试禁用 CLSH 端口（CLSH PA Switch=0 → WCDHWP active_ports=1 仅 port1 ch_mask=0x3）：上电正常、RUNNING 稳定，但 346f 仍=0x60（PDM watchdog 持续触发）→ 无声。CLSH 端口不是关键。
- 关键对照：sm8250-mtp.dts（wcd9380 + q6dsp 旧架构，upstream 参考）：
  - wcd-playback link: `<&wcd938x 0>, <&swr1 0>, <&rxmacro 0>`；wcd-capture: `<&wcd938x 1>, <&swr2 0>, <&txmacro 0>` —— **swr2 应为 dai 0**，我们 DTS 是 `<&swr2 1>`（历史改动，待改回）。
  - swr1 的 slave 只有 `qcom,rx-port-mapping = <1 2 3 4 5>`（无 qcom,rx-channel-mapping）；
  - swr2 的 slave `qcom,tx-port-mapping = <2 3 4 5>`（wcd9380）。
- 对比 wcd938x-sdw.c 与 wcd937x-sdw.c：sdw hw_params 逻辑一致（ch_count 起始 1、bps=1 等）；core 对 SDW_DPN_SIMPLE 端口跳过 slave HCTRL/SampleCtrl2/BlockCtrl3 写入，但 wcd938x 同为 SIMPLE（同样行为）→ 非根因。
- wcd937x get_channel_map 返回 master_channel_map（rx-channel-mapping 填充），set_channel_map 无消费者（sdw.c set_channel_map 对 wcd937x/swr/rxmacro 均 ENOTSUPP）→ channel_map 基本 no-op。
- sm8250.c machine driver：已含 "xiaomi,gauguin-sndcard"（.data="sm7225"）；qcom_snd_sdw_startup 用 cpu_dai->name 分配 sruntime；prepare 调 sdw_prepare_stream+sdw_enable_stream。
- 当前状态：ULP 组合下 WCD9370 完整上电（3008=cf,3009=f8,30d3/30d6=b4,3408=0b,3409=fb）、SWR1 master/slave 端口配置+CHANNELEN 全部写入且活动 bank 可见、ADSP 播放流 RUNNING 30s 正常；但 WCD9370 346f INTR_STATUS_1=0x60（HPHL/HPHR PDM watchdog 持续触发）→ 数据未进入 WCD9370 数字域。静态代码/DTS/寄存器对比已基本穷尽。
- 下一步建议：切回 vendor/Android（或 LOS 4.19）在正常出声下抓 WCD9370 与 SWR1 寄存器作对照（最可能一次定位），或继续主线盲试。

### 续26：刷回主线丢配置 → 离线重建 rootfs → 定位并修复 40s 自动重启（ADSP sensor_process 崩溃）（2026-12-19 17:20~19:05）

**背景与失误**
- LOS 抓 golden 寄存器后刷回主线：fastboot flash boot boot-apps76-sspback.img + erase userdata + flash wlfw3(22.04) + reboot。
- 刷 LOS 前未备份旧 rootfs（24.04.3 完整配置），清 data 即丢失：sshd/alsa-utils/python3/NetworkManager/wpa 配置/SSH 公钥等全部没了（用户指出失误，已道歉）。
- 用户给 Wi-Fi 密码（ChinaNet-Yao），用于新 rootfs 的 wpa 配置。

**离线重建 rootfs（用户指示：按对话记录把包编进 rootfs）**
- 基础：ubuntu/root 树（24.04.3，含 10-usb.network）。
- chroot（qemu binfmt + 清华 ubuntu-ports noble 源）apt 装：openssh-server、alsa-utils、python3、rfkill、iputils-ping（先 apt -f install 修破损）。
- rootfs_configure.py 写入：/root/.ssh/authorized_keys(WSL 公钥)、wpa_supplicant-wlan0.conf、20-wlan0.network(静态 192.168.0.***)、wpa-wlan0.service、wdt-feed.service、sleep mask（disable-sleep.conf + mask 4 targets）、enable ssh/networkd。
- mke2fs 3GB → out/ubuntu-rootfs-3g-1219.img（sha ccef20a4…）；initramfs 也已加早期喂狗+强制预置 wdt-feed/sleep mask（boot-apps77-wdt.img，#141）。

**40~48 秒自动重启定位过程**
- 现象：每 ~30-48 秒复位，无 panic、无关机日志；电量 71% 充电中；dtbo 已 erase 无效；wdt-feed active 且 /dev/watchdog 被每 2s 喂（dmesg 刷 "watchdog did not stop!"）仍复位。
- 多次串口 com25_run.ps1（重试）+ dmesg -w 捕获（out/dmesg_w2.txt）抓到：uptime 48.19s `PDM: service 'sensor_process' crash ... USER-PD DOG detects stalled initialization` → remoteproc0 crash detected in adsp → recovering adsp → q6afe APR 报错 → 随即死机复位。
- 结论：这是 12/19 早上"传感器修复前"的老环境问题（ADSP 每 40s sensor_process 崩溃）；新 rootfs 缺 hexagonrpcd/sensors 配置 → 崩溃重现并导致硬复位循环。此前"43s 硬复位"记录亦同因。

**恢复 sensors（hexagonrpcd）到 rootfs**
- 交叉编译 hexagonrpcd（PR31 源码 dl/hexagonrpc-pr31）：aarch64-linux-gnu-gcc -D_GNU_SOURCE -I/tmp/frpcinc(内核 7.3.7 uapi misc/fastrpc.h 有 attr 字段) hexagonrpcd/*.c hexagonrpcd/interface/*.c libhexagonrpc/*.c libhexagonrpc/interface/*.c → /usr/local/bin/hexagonrpcd（71848B，支持 -s / -O DIR）。
- 部署到 rootfs 树 /usr/share/qcom/sm7225/Xiaomi/gauguin/：sensors/config(41 json)、sensors/sns_reg.conf、sensors/registry(119，从设备 sda23 persist 提取 tar 8KB)、acdb/(vendor acdbdata)、socinfo/(family=Snapdragon machine=SM7225 revision=1.0 serial=3944683096 soc_id=459 hw_platform=MTP platform_subtype=0x00000000 platform_subtype_id=0 platform_version=0x00000000)、dsp/adsp/。
- udev：10-fastrpc.rules、99-gauguin-sensors.rules(ACCEL_MOUNT_MATRIX="-1,0,0;0,-1,0;0,0,1")。
- systemd：hexagonrpcd-adsp-rootpd.service（-f /dev/fastrpc-adsp -d adsp；去掉 ConditionPathExists=/dev/fastrpc-adsp）、hexagonrpcd-adsp-sensorspd.service（+ -s -O /var/lib/hexagonrpcd/overlay），均 enable。
- 用户/组 fastrpc（uid 999 gid 993）；/var/lib/fastrpc、/var/lib/hexagonrpcd/overlay。
- 重新 mke2fs → out/ubuntu-rootfs-3g-1219b.img（3GB，sha f4ec264ad59342fe621c8069fa3f2200ea76c9e0095fdcfc2e68578960d4ac6d）；fastboot erase userdata + flash + reboot。

**验证结果**
- 内核 #141（boot-apps77-wdt）启动成功；SSH root@192.168.0.*** 免密可用；
- uptime 22→73→139 秒持续增长（越过 48s 崩溃点）；dmesg `sensor_process.*crash` 计数 = 0；ext4 无错误；
- hexagonrpcd-adsp-rootpd / hexagonrpcd-adsp-sensorspd / wdt-feed / wpa-wlan0 全部 active。

**待办**
- （可选）恢复传感器用户态：libssc 0.4.4 + iio-sensor-proxy 3.9（需 chroot 装 dev 依赖编译；对 ADSP 稳定非必需）
- （可选）其余 12/13~12/19 装的包（Phosh/pipewire/wireplumber/gnome 等）按需补
- 继续音频：LOHIFI 模式验证（CLS_H_LOHIFI + CLSH_DSM_OUT 等）

### 续27：全量恢复 rootfs 组件（Phosh/pipewire/NM/传感器用户态）+ root 密码 ******（2026-12-19 19:05~19:58）

**用户要求**：把之前（12/12~12/19）的包全恢复（libssc + iio-sensor-proxy、Phosh/pipewire/wireplumber 等）再继续音频；root 密码设 ******。

**chroot 大安装**（chroot_install2.sh；开头重注册 qemu binfmt——WSL 空闲后 binfmt 会丢）
- apt（清华 ubuntu-ports noble）：phosh phoc phosh-osk-stub gnome-settings-daemon gnome-control-center seatd kbd libcap2-bin pipewire wireplumber pipewire-pulse network-manager systemd-timesyncd + 编译依赖（meson ninja-build pkg-config libglib2.0-dev libqmi-glib-dev libprotobuf-c-dev protobuf-c-compiler libgudev-1.0-dev libpolkit-gobject-1-dev libudev-dev gobject-introspection libgirepository1.0-dev python3-dev libmbim-glib-dev protobuf-compiler python3-pip）+ iio-sensor-proxy(3.5) → INSTALL2_RC=0（725 包解包）。

**配置**（rootfs_configure2.sh）
- root 密码 ******（chpasswd，shadow 为 $y$ yescrypt）。
- gauguin 用户 uid 1000，组 audio(29)/video(44)/input(997)/render(994)/seat(988)；密码同为 ******。
- phosh.service → graphical.target.wants 符号链接；default.target → graphical.target；drop-in phosh.service.d/tty7.conf: ExecStartPre=/usr/bin/chvt 7；weston 未 enable（保留 weston/consolehub/字体/wqy/zh_CN.UTF-8 于树中）。
- NetworkManager：/etc/NetworkManager/system-connections/ChinaNet-Yao.nmconnection（wifi psk + ipv4 manual 192.168.0.***/24, gw 192.168.0.1, dns 192.168.0.1;223.5.5.5）；conf.d/99-unmanaged-usb.conf（usb0 留给 networkd）；enable NM；删除 wpa-wlan0 的 enable、20-wlan0.network 改名 .bak；enable systemd-timesyncd。

**libssc + iio-sensor-proxy 3.9 编译**（chroot_build_ssc.sh，后台 qemu 编译）
- pip install meson==1.6.1（覆盖 1.3.2）；apt remove iio-sensor-proxy(3.5)。
- libssc 0.4.4（源码 /home/yao14/gauguin/libssc）meson --prefix=/usr/local → LS_SETUP/BUILD/INST=0（libssc.so、ssccli）。
- iio-sensor-proxy 3.9（dl/iio-sensor-proxy-3.9.tar.gz）meson --prefix=/usr -Dssc-support=enabled -Dtests=false → IIO_SETUP/BUILD/INST=0；udev 80-iio-sensor-proxy.rules 24/25 行 fastrpc-adsp*/sdsp* 已含 ssc-light ssc-compass ssc-accel ssc-proximity。
- 清理 /root/ssc-build 与 apt 缓存（树 3.3G）。

**镜像与刷入**
- mke2fs 4608M → out/ubuntu-rootfs-4608m-1219c.img（sha256 abcbfaec599ad4957d90d8e96ceba7476570ad39712ffed41c9ad0c6f69c0863）。
- fastboot：erase userdata → flash（4 sparse 块 79s）→ reboot。
- 内核仍是 #141（boot-apps77-wdt，含喂狗 initramfs）。

**验证（SSH）**
- uptime 25→74 秒持续增长；sensor_process crash 计数 0；
- active：phosh / ssh / NetworkManager / systemd-networkd / hexagonrpcd-adsp-rootpd / hexagonrpcd-adsp-sensorspd / wdt-feed / seatd / bluetooth / iio-sensor-proxy；
- wlan0 UP 192.168.0.***/24；nmcli 活动连接 ChinaNet-Yao:wlan0；
- loginctl：session 3 = gauguin(1000) seat0 tty7 active（Phosh 会话）；phosh active；
- ssccli --sensor accelerometer：X=0.053 Y=0.184 Z=9.748 m/s²（正常）；
- getent shadow root 前 3 字符 $y$（密码 ****** 已设）；gauguin uid=1000 组齐全。

**下一步**：继续音频（LOHIFI 模式验证：CLS_H_LOHIFI + CLSH_DSM_OUT 等，ALSA aplay 测试）。

### 续28：移动数据"感叹号"与自动旋转修复（2026-12-19 20:00~20:30）

**用户反馈**：进入 Phosh 后移动数据有问题、控制中心"自动旋转变手动旋转"；追问"移动数据为什么还有感叹号"。

**移动数据排查与修复**
- 根因1：重建的 rootfs 缺 /lib/firmware/qcom/modem_pr（tqftpserv 读 MCFG 配置）→ dms band-capabilities=none → QMI (52) DeviceNotReady。已从 /home/yao14/gauguin/modem_pr_dump 补回（258 文件 20MB，out/modem_pr.tar.gz），设备 /lib/firmware/qcom/modem_pr 与 rootfs 树同步；重启后 registered / LTE / CHN-CT / 57%。
- 根因2：ModemManager 1.23.4 qcom-soc 开机探测 race：`couldn't check support for device 'qcom-soc': not supported by any plugin` → 无 modem 对象；systemctl restart ModemManager 恢复。兜底：/usr/local/bin/modem-boot-fix（每轮 15×4s 轮询 mmcli -L，无 modem 则 restart ModemManager，最多 4 轮）+ modem-boot-fix.service（oneshot/enabled）。
- 根因3（感叹号根因）：之前用 `mmcli -m 0 --simple-connect apn=ctnet` 只让 MM 分配 bearer IP，NM 不认（qrtr0 gsm disconnected、qmapmux0.0 unmanaged）→ Phosh/NM 认为移动数据未连接，显示感叹号。改为 NM 自己管：`nmcli connection add type gsm ifname qrtr0 con-name ctnet apn ctnet` + `nmcli connection up ctnet` → qrtr0 gsm connected ctnet，qmapmux0.0 自动配 10.128.61.11/29 + IPv6，默认路由：wlan0 metric 600、qmapmux0.0 metric 700。
- 持久化：nmcli 生成的连接落在 /run/NetworkManager/system-connections/netplan-NM-<uuid>.nmconnection（tmpfs，重启会丢）→ 复制到 /etc/NetworkManager/system-connections/ctnet.nmconnection（chmod 600）、删 /run 文件、`nmcli con reload`。
- 现状（16:25 UTC 查）：nmcli general `connected / full`；qrtr0 gsm connected ctnet；mmcli state connected、signal 60%、CHN-CT、registration home、packet attached。modem-data 旧 service/脚本已删除并 disable。

**自动旋转变手动——排查与修复**
- 根因：开机 phosh 16:13:31 启动，早于 iio-sensor-proxy 就绪（'registry' sensor timed out after 30s，16:14:09 才 Mount matrix 就绪）→ phosh 判定无加速度计 → 控制中心只剩手动旋转。
- 修复：/usr/local/bin/wait-iio-accel（轮询 net.hadess.SensorProxy HasAccelerometer=b true，2s×40，最长 80s）；phosh.service.d/wait-iio.conf（ExecStartPre=/usr/local/bin/wait-iio-accel）；iio-sensor-proxy.service.d/after-hexagon.conf（After/Wants=hexagonrpcd-adsp-sensorspd.service）。
- 验证：systemctl restart phosh → journal `wait-iio-accel: ready`；HasAccelerometer=true，AccelerometerOrientation=undefined（平放正常），AccelerometerTilt=face-up。待用户在屏幕确认控制中心恢复"自动旋转"。

**rootfs 树同步（sync_rootfs_tree.sh + sync_rootfs_tree2.sh）**
- 备份 /home/yao14/gauguin/ubuntu/root_backup_sync28（含旧 modem-data 3 文件）。
- 树中删除 modem-data.service / modem-data-up / wants 符号链接；install modem-boot-fix(755)、wait-iio-accel(755)、modem-boot-fix.service(644)+multi-user.target.wants 符号链接、phosh.service.d/wait-iio.conf、iio-sensor-proxy.service.d/after-hexagon.conf、/etc/NetworkManager/system-connections/ctnet.nmconnection(600)；modem_pr 258 文件确认在树中。注意树文件属主 root，WSL 操作必须 sudo。
- 本次未重建镜像（设备端已直接生效）；下次重建 rootfs 镜像时树已含全部修复。

**未决/待确认**：用户在屏幕上确认 (1) 控制中心旋转按钮是否恢复自动旋转；(2) 移动数据感叹号是否消失。随后继续音频（LOHIFI 验证）。

### 续29：声音——RX HPH Mode 枚举错位修复(#142) + class-H 状态机修复(#144)；寄存器已与 LOS golden 完全一致，但仍无声（2026-12-19 20:20~21:00）

**方法**：用 out/los_golden/trace_play1.txt（LOS 正常出声时的 regmap_reg_write trace：wcd937x-slave 54 条 + bolero-cdc 65 条；时间戳 1051.9 播放开始 / 1052.96 / 1070.0 结束——后半的 0x14/0x40/0x64/0x8c 是关断序列，不是稳态）逐项对照主线寄存器。

**修复1（#142，boot-apps78-hphtext.img，sha256 6567faaf9dcfcbb9967543514c90ed1f03f31364e5774073f92b3897f310e67c）**
- 根因：wcd937x.c 的 rx_hph_mode_mux_text 多了一个 "CLS_H_INVALID" 占位（index1），与 wcd-clsh-v2.h 的 enum wcd_clsh_mode 错位 1：映射变 0=NORMAL,1=INVALID,2=HIFI,3=LP,4=AB,5=LOHIFI,6=ULP...（enum 实为 0=NORMAL,1=HIFI,2=LP,3=AB,4=LOHIFI,5=ULP,6=AB_HIFI,7=AB_LP,8=AB_LOHIFI）。→ 之前选 "CLS_H_LOHIFI" 实际存成 CLS_H_ULP（3009=fc）、选 "CLS_H_ULP" 存成 CLS_AB_HIFI（f8）、CLS_AB 等也都错。vendor 的表是 index0=INVALID? 实际 vendor index1..6=HIFI/LP/AB/LOHIFI/ULP/AB_HIFI 对齐 enum。
- 修复 out/patch_hphtext.py：文本表改为 CLS_H_NORMAL, CLS_H_HIFI, CLS_H_LP, CLS_AB, CLS_H_LOHIFI, CLS_H_ULP, CLS_AB_HIFI, CLS_AB_LP, CLS_AB_LOHIFI；put switch 补 case CLS_AB_LOHIFI。备份 wcd937x.c.bak-hphtext。
- 验证：设 CLS_H_LOHIFI 后 3009=f4、3133/3136=86、3008=cd、3138=20 等与 LOS golden 一致。

**修复2（#144，boot-apps80-clshfsm.img，sha256 6b9c6404f267bcd291f99d4b55f6d9df980965eac91c963c3b2bc64e3904a787；#143 为带调试日志的中间版本）**
- 现象：播放中 3098=1c、3099=02、30af=b0（=force_iq_ctl 中间值）而 LOS golden 是 3098=3a、3099=00、30af=f0；idle 时反而是 3a/f0。
- 根因：mainline wcd_clsh_ctrl_set_state 丢了 vendor wcd_cls_h_fsm 的位掩码合并语义。wcd937x 的 HPHL PA 与 HPHR PA 各调一次 set_state(PRE_DAC, HPHL/HPHR, enable)：第一次（HPHL）走完整 enable（force_iq→fb_ctrl→buck_ctrl），第二次（HPHR）users 计数已 1→2 跳过 fb_ctrl/buck_ctrl 但 force_iq_ctl 无条件又跑一遍，把 3098/3099/30af 覆盖回 1c/02/b0。vendor 组合状态（HPHL+HPHR=6）用空 handler（wcd_clsh_state_hph_st），不重跑。
- 证据：#143 临时补丁 out/patch_clsh_log.py 在 wcd-clsh-v2.c 加 CLSH3 dev_info 日志，实测日志：`set_state req=2 en=1 mode=4`（HPHL 全套）→ `set_state req=4 en=1 mode=4`（HPHR 又 force_iq/fb_ctrl users=1/buck_ctrl users=1）。
- 修复 out/patch_clsh_fsm.py：PRE_DAC 时若 ctrl->state & nstate 直接 return；仅当 ctrl->state==IDLE 才真正 _wcd_clsh_ctrl_set_state(ENABLE)；ctrl->state |= nstate；POST_PA 对称（清位后仅当 state==IDLE 才 DISABLE）。备份 wcd-clsh-v2.c.bak-clshlog / .bak-clshfsm（CLSH3 日志仍留在 #144 里）。
- 验证：播放中 3008=cd、3009=f4、3098=3a、3099=00、30af=f0、3133/3136=86、3138=20、30bf=c2、30d1=42、3465/3466=13、346c=9f、346f=00 —— 与 LOS golden 播放态 100% 一致；rxmacro 播放启动写序列（0x400=24/404=48/408=65/40c=8f/418=4/440=9/480=24/...0x28=80/0x3c=80/0x180=5/0x188=6/0x200=1）也一致。

**但仍无声（用户确认）**
- LOHIFI 15s 440Hz：无声；CLS_AB（#144 下正确枚举，3008=c3/3009=fc/3133=81）12s：无声；48k/44.1k/stereo/mono 全部 RUNNING 且无 DSP 报错。
- DAPM：codec-0 IN1_HPHL/IN2_HPHR/CLS_H_PORT/RX1/RX2/RDAC1/HPHL_RDAC/HPHL/HPHR_RDAC/HPHR 全 On；rxmacro RX AIF1 PB/RX_MACRO RX0/RX1 MUX/RX_RX0/RX_RX1/INT0_1 MIX1/INT0 DEM MUX/INTERP/HPHL_OUT/HPHR_OUT/RX_MCLK 全 On。
- regulator：vreg_l11a 1800mV、vreg_l14a 1800mV、vreg_bob 3000mV 已上电（与 vendor 供电映射一致）。
- 音量：RX_RX0/RX_RX1 Digital Volume=84 且 Mix Digital Volume 也 84；HPHL/HPHR Volume=0（invert=1→最大）。HPH Type=2（stereo 检测）、HPHL/HPHR Impedance=563/581Ω。fsa4480 disabled（usbc-audio-supported=0，3.5mm 直连 WCD9370）。
- 用户提到“两下嘈杂声”→ 追问确认是插头接触噪声，不是有效输出。

**剩余未对齐/疑点**
1. SWR master port1 HCTRL：写 0xf0（dmesg SWRTP-HCTRL）但读 0x1134=0x00，bank1 0x1174 也 0；port1 bank1 PORT_CTRL(0x1164)=0x03（EN_CHAN=0）而 bank0=0x3000003（EN_CHAN=3）；port2 的 HCTRL 之前能读回 0x63。
2. vendor wcd937x.c hphl_pa_event PRE_PMU 会调 swr_slvdev_datapath_control(rx_swr_dev,dev_num,true) → master->slvdev_datapath_control = swrm_slvdev_datapath_control：swrm_get_port_config + swrm_apply_port_config + 写 FRAME_CTRL + enable_bank_switch + swrm_copy_data_port_config(双 bank 同步)；mainline 无此函数（只在 probe/hw_params 由 SDW core 走标准路径）。
3. vendor hphl_dac_event 多一步 efuse16==0x02 && (ANA_HPH&0x0C)==0x0C → RX_BIAS_HPH_LOWPOWER 0xF0←0x90（LOHIFI 不触发）；hphl_pa_event POST_PMU 有 update_wcd_event(WCD_BOLERO_EVT_RX_MUTE) → rxmacro BOLERO_MACRO_EVT_RX_MUTE（未细查）。
4. vendor wcd_clsh.c wcd_clsh_state_hph_l 等还有 CLSH 的 buck/flyback 首尾（与 mainline 基本一致）。

**产物/脚本**：out/patch_hphtext.py、patch_clsh_log.py、patch_clsh_fsm.py、build_hphtext.sh、build_clshlog.sh、build_clshfsm.sh、flash_hphtext.sh、flash_clshlog.sh、flash_clshfsm.sh、lohifi_test*.sh、lohifi_snap.sh、lohifi_play15.sh、tone_test.sh(+run_tone_test.sh)、diag144.sh、diag144b.sh、hctrl_check.sh、refs_*.sh；out/boot-apps78-hphtext.img、out/boot-apps80-clshfsm.img（已刷入）、out/diag144/（#144 寄存器 dump）。设备：内核 #144（7.3.7 #144 SMP PREEMPT Sat Dec 19 20:28:35 CST 2026），/root/boot-sde55-backup-1219-2020.img（#141 备份）、2030.img（#142 备份）、2025.img（#143 备份）。

**下一步待做**：排查 SWR 主控 port1 配置（HCTRL/bank1/双 bank 同步）或抓 LOS 时 SWR 主控寄存器作对照；查 BOLERO_MACRO_EVT_RX_MUTE 等 vendor 差异。

### 续30：备份 boot/userdata（python HTTP 流式回读）→ 刷回 LOS（boot+dtbo）→ 格式化 data 并重启（2026-12-19 20:35~21:25）

**用户要求**：回读 boot 和 data 通过 python 网络服务传回电脑备份，然后刷回 LOS；后上传 LOS 的 boot.img(128MiB)/dtbo.img(32MiB)，指示"刷完格式化data开机"。

**设备端 python 流式 HTTP 服务**（out/pyhttp_dev.py，端口 8899，直接读块设备不落盘）
- `/boot.img` = /dev/sde55 前 128 MiB (134,217,728)；`/userdata.img` = /dev/sda35 前 4608 MiB = 4,831,838,208 字节（=1179648×4096）；支持 Range；systemd-run --unit=pyhttp 启动（后加 nice -n 10 / ionice -c 3）。
- 踩坑：① `pkill -f pyhttp_dev.py` 会匹配 ssh 自身命令行把自己杀掉 → 用 `[p]yhttp_dev.py`；② ssh '多行单引号块' 曾无输出/RC255 → 改用 `ssh 'bash -s' < 文件`。
- 下载期间设备重启 2 次（均在高负载传输中/后），日志只有 `watchdog did not stop!` 刷屏，疑为 wdt-feed 喂狗饿死触发硬件看门狗复位；支持 Range 续传未丢数据。重启后 /tmp 丢失需重传 pyhttp_dev.py。

**备份产物（C:\Users\yao14\Documents\Trae-CN\temp_20261204_01\backup\）**
- boot_mainline_144_20261219.img：134,217,728 B，sha256 adfef3d187ff4672324b8b85e814147a93918c152734f9f6d5b72fa81fab02ad；前 50,085,888 字节与 out/boot-apps80-clshfsm.img(#144) 逐字节一致 ✓（cmp OK）
- userdata_ubuntu_1219c_20261219.img：4,831,838,208 B（4608 MiB），sha256 8c595ea95ce5a256d314ca1d3644f9f67703e776b2c23638f414ee25f27dcbdf
- 采样校验（设备 /dev/sda35 vs 电脑文件，各 1MiB sha256）：1GiB / 3,078,522,880 / 3,078,619,136 / 3,078,715,392 / 4,800,000,000 / 4,830,693,376 六处全部一致 ✓；仅 offset 0 不同（重启后 ext4 superblock 更新，正常）。注：4,831,838,208 先前被误算成 4,831,741,952（虚惊）。

**刷 LOS（用户上传附件复制到 out/los-boot-20261219.img、out/los-dtbo-20261219.img）**
- LOS boot.img：128 MiB，Android bootimg（kernel 0x8000、ramdisk 0x1000000、page 4096、androidboot.hardware=qcom），sha256 19305fd0e4ba5274af87f7512e8367146ca780c86a1ac02cd011f7c5879da579
- LOS dtbo.img：32 MiB，sha256 eb1ffb3414696598d69333f99053043768dd92a74cfae182e73dccc0a6b1c94c
- 设备 /root/los-boot.img、/root/los-dtbo.img（设备 sha256 一致）→ dd 到 /dev/disk/by-partlabel/boot (sde55) 与 dtbo (sde45)，conv=fsync → cmp 校验 BOOT_VERIFY_OK/DTBO_VERIFY_OK，boot 回读 sha256=19305fd0… 一致。

**格式化 data**
- metadata(sda18) wipefs(ext4 53 ef) + 前 16MiB 清零；userdata(sda35) wipefs 因挂载 busy 失败但 `dd if=/dev/zero of=/dev/sda35 bs=1M count=64 conv=fsync` 成功；cache(sda30) wipefs + 前 16MiB 清零。
- 之后 rootfs 已损坏（ls 报 Structure needs cleaning），/sbin/reboot 不可用 → ssh `echo b > /proc/sysrq-trigger` 触发内核立即重启 → 设备下网（进入 LOS）。未 sync（避免把缓存写回已清的 superblock）。
- 状态：设备已重启进 LOS（data 已清 → 无 WiFi 凭据，需在屏幕完成初始设置）。
- 用户观察：**每次开机耳机都会响一下杂音**（对音频调试是重要线索：开机时 HPH/模拟侧有输出能力）。

**新增脚本**：out/pyhttp_dev.py、start_http_backup4.sh、remote_start_http.sh、resume_dl.sh、verify_sample.sh、remote_sample_hash.sh、build_fixed_userdata.py(弃)、inspect_seam.py、do_flash_los_parts.sh、remote_flash_los_parts.sh、run_wipe_data_reboot.sh、remote_wipe_data_reboot.sh、run_reboot_now.sh、remote_state_now.sh。

### 续30：备份 boot/userdata（python HTTP 流式回读）→ fastboot 刷 LOS（boot+dtbo）→ `fastboot -w` 格式化 data 并重启（2026-12-19 20:35~21:35）

**备份（已完成，文件在 backup/）**
- 设备端 out/pyhttp_dev.py 流式 HTTP（端口 8899；/boot.img=sde55 前 128MiB；/userdata.img=sda35 前 4608MiB=4,831,838,208B；支持 Range；systemd-run --unit=pyhttp，nice/ionice）。踩坑：`pkill -f pyhttp_dev.py` 会杀 ssh 自己 → 用 `[p]yhttp_dev.py`；ssh 多行单引号块 → 改 `ssh 'bash -s' < 文件`。传输中设备因看门狗复位过两次（日志 watchdogs did not stop 刷屏，疑 wdt-feed 饿死），Range 续传完成。
- backup/boot_mainline_144_20261219.img：134,217,728 B，sha256 adfef3d187ff4672324b8b85e814147a93918c152734f9f6d5b72fa81fab02ad；前 50,085,888 B 与 out/boot-apps80-clshfsm.img (#144) 一致 ✓
- backup/userdata_ubuntu_1219c_20261219.img：4,831,838,208 B（4608 MiB），sha256 8c595ea95ce5a256d314ca1d3644f9f67703e776b2c23638f414ee25f27dcbdf；采样 6 处（1GiB、3,078,522,880、3,078,619,136、3,078,715,392、4.8G、4.8307G）设备 vs 电脑 sha256 全部一致 ✓（offset 0 因重启后 superblock 更新不同，正常）。
- 说明：之前误把 4608MiB 算成 4,831,741,952，实际 =1179648×4096=4,831,838,208，备份文件本就正确无重复。

**刷 LOS（先 dd 后改用 fastboot；用户让进 fastboot 重刷）**
- 之前 dd 尝试：dd boot/dtbo 成功（cmp OK）、清 metadata/userdata 前64MiB/cache 前16MiB；但 `reboot` 缺失+rootfs 损坏 → 用 `echo b > /proc/sysrq-trigger` 重启，但因之前清 data 方式不正规，用户进 fastboot 要求重刷。
- 最终 fastboot（设备 75c853cf gauguinpro）：`fastboot flash boot out/los-boot-20261219.img` OK；`fastboot flash dtbo out/los-dtbo-20261219.img` OK；`fastboot -w`（erase userdata + mkfs.f2fs 1.16.0 成功 total sectors 224452568，erase cache + mke2fs，erase metadata）；`fastboot erase metadata` OK；`fastboot reboot` OK。
- LOS 文件：out/los-boot-20261219.img（128MiB，sha256 19305fd0…）、out/los-dtbo-20261219.img（32MiB，sha256 eb1ffb34…）。
- 现状：设备重启中，进入 LOS（data 已格式化为 f2fs，需在屏幕完成初始设置）。
- 用户线索：**每次开机耳机都会响一下杂音**（音频调试后续可用）。

### 续31：LOS 启动验证（2026-12-19 21:4x）
- 用户告知"已连接"。adb devices：75c853cf device。`getprop`：ro.lineage.build.version=24.0、ro.build.version.release=17、sys.boot_completed=1 → LOS 正常启动。
- `adb root` 成功（adbd 重启为 root, uid=0）。
- LOS 内核：4.19.325-cip136-st20-perf-g1c2e4f51c67e（#1 SMP PREEMPT Wed Dec 2 2026）。
- 诊断接口：无 /sys/kernel/debug（CONFIG_DEBUG_FS is not set）、CONFIG_KPROBES is not set、无 /dev/mem → 在 LOS 上无法直接读 SWR 主控寄存器 golden；tracefs 有 regmap_reg_write / asoc DAPM tracepoints（可与之前 out/los_golden 同样方式抓）。

### 续32：LOS golden2 抓取（2026-12-19 21:5x）
- 用户"你不是要点东西吗" → 在 LOS（adb root）上补抓 golden。
- 准备：生成 out/t2.wav（440Hz 48k 立体声 15s）→ adb push /sdcard/Music/t2.wav → am broadcast MEDIA_SCANNER_SCAN_FILE → content query 得 _id=38。
- out/los_golden2.sh：tracefs（/sys/kernel/tracing）开 regmap_reg_write + asoc/snd_soc_dapm_widget_power，16MB buffer；am start 播放 org.lineageos.twelve；4s+3s 后停；抓 irq_before/irq_during、dmesg、media_state。
- 结果（out/los_golden2/）：
  - trace_play2.txt 6077 行：wcd937x-slave 31 条写、bolero-cdc 37 条写 → 与 trace_play1 启动序列逐条一致（3408 1→3008 1→…→346c 9f；bolero 1180 5…0 0）。
  - 40 条 DAPM 上电顺序：RX_MACRO_AIF1 Playback → RX AIF1 PB → RX_MCLK → RX_MACRO RX1/RX0 MUX → RX_RX1/RX_RX0 → INT*_1 MIX1 INP0 → MIX1 → INTERP → SEC MIX → MIX2 → DEM MUX → HPHR_OUT/HPHL_OUT → IN2_HPHR/IN1_HPHL → CLS_H_PORT → VDD_BUCK → RX2/RX1 → RDAC2/RDAC1 → HPHR_RDAC/HPHL_RDAC → HPHR PGA/HPHL PGA → HPHR/HPHL → MultiMedia1 Playback → MM_DL1 → RX_CDC_DMA_RX_0 Audio Mixer → RX_CDC_DMA_RX_0 → BE_OUT。
  - 中断差（before→during）：swr_master_irq (399/400) 各 +2；其余为日常噪声（IPI/arch_timer/i2c 等）。
  - dmesg 空（LOS 限制）；无 debugfs（CONFIG_DEBUG_FS=n）→ vendor swr 的 swrm_peek/swrm_reg_dump（swr-mstr-ctrl.c L2896-2907）不存在 → SWR 主控寄存器证据只能靠主线自己；vendor 也无 /dev/mem。
- 结论：LOS 能抓到的 golden 与之前一致，无新差异；主线 #144 与之完全一致这一结论保持。

### 续33：回主线遇 ext4 needs_recovery → e2fsck 修复镜像 → fastboot 重刷成功（2026-12-19 22:0x~22:3x）
- 用户"继续" → 从 LOS 回主线：`adb reboot bootloader` → `fastboot erase dtbo` + `fastboot flash boot out/boot-apps80-clshfsm.img` + `fastboot flash userdata backup/userdata_ubuntu_1219c_20261219.img` → reboot。
- 结果卡在 initramfs shell（COM25 提示 /sys/kernel/config/usb_gadget/g1 #）：`EXT4-fs (sda35): error loading journal`。查看 initramfs init（/home/yao14/gauguin/initramfs-build/init）：挂 /dev/sda35→若无 /data/sbin/init 则停 shell。
- 根因排查：
  - 镜像 features 含 needs_recovery，Journal sequence 0x2558/start 3327（备份时系统在跑，journal 未回放且可能不完整）→ 设备上 jbd2 回放失败。
  - 排除 sparse 洞：串口读设备 zero 区（offset 2072/2073 MiB）为全零（此前 erase 已归零）。
  - 尝试 1：initramfs 里清超级块 RECOVER 位（c6 02 00 00→c2 02 00 00 @abs1120）→ mount 报 Bad message；dmesg: `VFS: Found ext4 filesystem with invalid superblock checksum`（metadata_csum）。尝试按 e2fsck 同款 crc32c(sb[:0x3FC], init=0xffffffff 无 final xor，已在 fixed 镜像验证过) 重算写入 0x3FC（6f 18 3e f7）仍报 invalid checksum，放弃此路（设备 sb 已被改花，最终靠重刷解决）。
  - 尝试 2（失败）：misc 写 BCB `bootonce-bootloader` + reboot -f 想让 ABL 进 fastboot → 重启后 BCB 原样未清、仍回 initramfs（ABL 不认）。
  - 正解：WSL `e2fsck -fy /home/yao14/userdata_fix.img` 成功回放 journal 并修数字（features 去掉 needs_recovery；Journal start 0；free counts/bitmap 修正，58205 files 870918 blocks）；拷贝到 backup/userdata_ubuntu_1219c_20261219_fixed.img（sha256 969501ad26b3e771d301c52e3c2816c6e37f6b9e6f754593845180feeeba80f6）。
- 用户再次进 fastboot → `fastboot flash userdata backup/userdata_ubuntu_1219c_20261219_fixed.img`（5 sparse 块 102.6s）→ `fastboot reboot` → SSH BACK_OK：7.3.7 #144（uptime 0），card0 X5G 在，NM connected/full，phosh 启动中，modem-boot-fix 启动中，iio-sensor-proxy active。
- 经验：从运行中的系统热备的 ext4 镜像带 needs_recovery；重刷前务必在 host 侧 `e2fsck -fy` 修好（或干净关机后再备份）。fastboot 的 `erase userdata` 会把分区清零（sparse 洞为真零）。

### 续34：回主线后继续音频对照（vendor vs mainline 逐项）——全部一致，仍无声（2026-12-19 23:0x）
- 主线 #144 已恢复（e2fsck-fixed userdata + boot-apps80；SSH OK、card0 在、NM connected/full、phosh/modem-boot-fix 稍后 active）。
- 新对照项（全部一致）：
  - vendor rx_frame_params_default（kona-port-config.h）：port1 {si=3,o1=0,o2=0,hs=ff,he=ff,wl=1,bp_mode=ff,bgp=ff,lane=1}、port2 {31,0,0,3,6,7,0,ff,0}、port3 {31,11,11,ff,ff,4,1,ff,0} 等 → 与 mainline DTS swr1 的 sinterval/offset1/offset2/hstart/hstop/word-length/block-pack-mode/block-group-count/lane-control 完全一致。
  - qcom,mipi-sdw-block-packing-mode：vendor techpack 代码无此字符串（不解析）；port1 bp_mode=0xFF 跳过写 BLOCK_CTRL3（mainline 也是 0xff）→ 一致。
  - vendor enable_bank_switch：写 SWRS_SCP_FRAME_CTRL_BANK(bank) = ((row<<3)|col)，row=50 col=16 → 与 mainline sdw_bank_switch（broadcast 写 SDW_SCP_FRAMECTRL_B0/B1，wbuf=col|row<<3）等价；div2：mainline 无相关代码，vendor disable-div2-clk-switch=1 也不写 → 一致。
  - BOLERO_MACRO_EVT_RX_MUTE（vendor bolero/rx-macro.c rx_macro_event_handler）：切 BOLERO_CDC_RX_RX0_RX_PATH_CTL / PATH_MIX_CTL 的 bit4 (0x10 mute)；mainline 播放中 0x418/0x498=0x04（bit4=0，未静音）→ 一致。
  - qcom,msm-mbhc-hphl-swh/gnd-swh：仅 MBHC 检测开关极性（NC/NO），不影响音频通路。
  - mainline core：enable 写 next_bank 后 do_bank_switch 翻转；播放中 bank0 PORT_CTRL=0x3000003（EN_CHAN=3、si=3）为活动 bank，逻辑自洽。
- 用户线索：每次开机耳机响一下杂音 = MBHC 检测时 HPH PA 会输出测试信号 → 证明 HPH 模拟通路（PA/耳机口）工作正常；播放无声更指向数据未到 codec DAC→HPH 链（或全零数据）。
- 仍未解：SWR master port1 HCTRL(0x1134) 写 0xF0 读 0（port2 曾可读回 0x63）；其余状态全与 LOS golden 一致。

### 续35：用户转向 UEFI（停止音频继续）——UEFI 引导器调研（2026-12-19 23:3x）
- 用户："算了，先把UEFI做了吧"；经确认需求为 UEFI 启动菜单：A.Android B.Linux(当前) C.重启 D.关机 E.充电模式(最小核/关背光/单击电源显示信息3s/长按6或8s重启) F.recovery G.bootloader H.fastbootd I.擦除misc(misc可在 Android/Linux/bootloader 下写启动位置跳过UEFI；UEFI读后自动擦除) J.外置SD/USB启动 K.GUI文件管理 L.查看日志 M.更多。用户选择"你来调研"。
- 调研结论（报告存 UEFI_RESEARCH.md）：
  - 社区路线 = Renegade Project 的 edk2-msm（EDK2 UEFI for Qualcomm，ABL 当 Linux kernel+appended DTB 加载 boot 镜像；SimpleInit 做启动菜单/GUI/文件管理/日志；配置放 logfs 分区 simpleinit.uefi.cfg，支持 linux/efi/abootimg 模式，locates 按 GPT 分区名）。
  - edk2-msm 已有 Xiaomi sm7125(miatoll=Redmi Note 9 Pro，同代) 平台 Platform/Xiaomi/sm7125（状态 WIP：UFS/Buttons/ACPI/Android/Windows Y，Linux boot N，SD N）；SM7225/gauguin 无现成 port → 需新平台移植（参考 sm7125）。
  - SoC 支持状态页 SM7125 多项 N/W（平台尚在适配）。
  - 需要移植模块：平台骨架(.dsc/.fdf/SMEM/PIL)、UFS、DSI 面板显示（主线已有 NT36672C 驱动可复用）、按键、PMIC/充电、USB(dwc3)、SD(sdhc_2)、ACPI(可选)。
  - 菜单项映射：A/B/F 用 SimpleInit linux/abootimg；C/D 用 UEFI 复位/关机；E 自定义最小 app（轮询电源键）；G 写 reboot reason bootloader；H 导 fastbootd 或 UEFI 内 fastboot；I 自定义 misc 结构体 + 自动擦除；J 需 SD/USB 主机驱动；K/L SimpleInit 文件管理/日志；M 扩展。
  - 分阶段：Phase0 拉源码/装依赖/试编 sm7125 → P1 平台骨架+UFS → P2 按键+显示 → P3 引导 mainline Linux → P4 Android/recovery/bootloader/fastbootd → P5 misc 机制 → P6 充电模式/外置启动/文件管理/日志。
  - 风险：全新 SoC 移植、UEFI 驱动全要新写/移植；可 fastboot 兜底。

### 续36：UEFI P0 完成——edk2-msm 克隆 + miatoll(sm7125) 试编成功（2026-12-20 07:3x）
- 用户："vpn在7897"（WSL 里 127.0.0.1:7897 可直连代理 200；网关 192.168.0.1:7897 不通）；"开始"。
- WSL 依赖：git/curl/aarch64-gcc/clang/iasl/nasm/dtc/gettext/uuid-dev 已在；补装 gettext 得 msgfmt。
- clone：`git clone --recursive https://github.com/edk2-porting/edk2-msm /home/yao14/gauguin/edk2-msm`（经 7897 代理）→ 2.7GB，子模块全就绪：Common/edk2、Common/edk2-platforms、GPLDrivers/Library/SimpleInit、Platform/EFI_Binaries、tools/Installer。
- 试编 miatoll-huaxing：
  - 第1次 `--skip-rootfs-gen` 失败：缺 GPLDrivers/Library/SimpleInit/build/rootfs.c（首次构建不能跳 rootfs 生成）。
  - 第2次完整 `./build.sh -d miatoll-huaxing` → **BUILD_RC=0，50s**：FVMAIN 30484416B(99%满)、FVMAIN_COMPACT 7MB(5.99MB used)；BootShim.bin+SM7125_UEFI.fd→gzip→append miatoll.dtb→mkbootimg --header_version 1 → boot-miatoll-huaxing.img（6,582,272B，已拷 out/edk2-boot-miatoll-huaxing.img）。
- 平台结构：Platform/Xiaomi/sm7125/{miatoll.dsc,miatoll.fdf.inc,miatoll-huaxing.sh.inc,miatoll-tianma.sh.inc,AcpiTables/miatoll/,FdtBlob_compat/miatoll.dtb}；SoC 包在 Silicon/Qualcomm/sm7125；configs/sm7125.conf{FD_BASE=0xCE000000,FD_SIZE=0x700000}；configs/devices/miatoll-huaxing.conf{SOC_PLATFORM=SM7125,VENDOR_NAME=Xiaomi,PLATFORM_NAME=miatoll,BOOTIMG_OS_VERSION=11.0.0,OS_PATCH_LEVEL=2022-06,HEADER_VERSION=1}；Silicon/Qualcomm 有 sm6225/sm6375/sm7125/sm7150/sm7325/sm8150/... 等 SoC 包。
- 下一步 P1：基于 sm7125 建 Platform/Xiaomi/sm7225(gauguin) 平台（先摸底 Silicon/Qualcomm/sm7125 驱动组成）。

### 续37：UEFI P1 骨架——sm7225/gauguin 平台建立并编译通过（2026-12-20 07:4x）
- 用户问"是直接把这个放进linuxboot里吗"→ 说明不是 LinuxBoot：boot.img 的 kernel = BootShim.bin + gzip(SM7125_UEFI.fd) + dtb；BootShim.S 伪 ARM64 Image 头（ARM\x64 魔数 + text_offset/size），ABL 当内核加载，BootShim 把 FD 解压拷到 UEFI_BASE(=FD_BASE) 并跳转；UEFI 起来后 SimpleInit 再引导 Linux/Android。BootShim.Dualboot.S 还支持从 0x17FE00000 读 SimpleInit 留下的双启动消息（"RA"标记）→ 回跳到 _KernelStart。
- 收集 SM7225 硬件数据：主线 /proc/iomem（7.3.7 #144 在线）：RAM 0x80000000 起，reserved 区域：80000000-805fffff, 80600000-806fffff(RAM), 80700000-8087ffff, 80880000-808fefff(RAM), 808ff000-828fffff, 82900000-85ffffff(RAM), 86000000-8b715fff, 8b716000-8b7fffff(RAM), 8b800000-9affffff, 9b000000-9fffffff(RAM), a0000000-a23fffff, a2400000-bcbfffff(RAM, kernel code a2480000..), c0000000-c38fffff(reserved), c3900000-efe00fff(RAM), efe01000-f0400fff(rmtfs? res), f0401000-f0cfffff(RAM), f0d00000-f0d00fff(res), f0d01000-ffafffff(RAM), faa00000-ff9fffff(res), ffb00000-ffd00fff(res), ffd01000-1ffffffff(RAM 到 8GB 地址空间)，高端还有 1f8638000-1ff4fbfff 等 reserved。cmdline androidboot.bootdevice=1d84000.ufshc，面板 j17_36_02_0a。
  寄存器（/proc/iomem 列出）：gcc@100000、qfprom@784000、spi@880000、serial@884000、i2c@988000/990000、ufshc@1d84000、ufsphy@1d87000、ice@1d90000、rxmacro@3200000、swr1@3210000、txmacro@3220000、swr2@3230000、codec@3370000、pinctrl@33c0000 & @f100000、usb@a600000 & a6f8800、dispcc@af00000、mdss@ae00000、gpu@3d00000、gcc disp cc aaf0000、camcc ad00000、spmi@c440000、tsens c263000/c265000、watchdog@17c10000、gic 17a00000/17a60000、timer 17c21000。
  los24 dts 位置：los24/arch/arm64/boot/dts/vendor/qcom/lagoon.dts、gauguin-sm6350-overlay.dts 等（保留内存表参考）。
- 建骨架（机械复制+改名）：Platform/Xiaomi/sm7225/{gauguin.dsc,gauguin.fdf.inc,FdtBlob_compat/gauguin.dtb=主线dtb 71891B,AcpiTables/gauguin(沿用miatoll的DSDT占位)}；Platform/Qualcomm/sm7225/{sm7225.dsc,sm7225.fdf,Apriori.fdf.inc,dxe.fdf.inc,FdtBlob/sm7225-generic-msd.dtb=主线dtb, sm7225-qrd.*}；Silicon/Qualcomm/sm7225/{sm7225.dec + 6 个 Lib(PlatformMemoryMapLib/PlatformPeiLib/PlatformPrePiLib/RFSProtectionLib/MsPlatformDevicesLib/SOCSmbiosInfoLib)+AcpiTables}; configs/sm7225.conf(FD_BASE=0xCE000000 FD_SIZE=0x00700000)；configs/devices/gauguin.conf。sed 全局替换 sm7125→sm7225/miatoll→gauguin/atoll→sm7225。
- 编译踩坑：①脚本 cd ../.. 少一级导致半途失败(已补)；②Platform/EFI_Binaries/Drivers/sm7225 不存在→先 cp -a sm7125 占位；③mv FdtBlob/sm7125-generic-msd.dtb 少写了目标前缀→文件跑到顶层，修好后放主线dtb 到 FdtBlob。
- 结果：`./build.sh -d gauguin` **BUILD_RC=0（07:43:37）** → boot-gauguin.img 6,049,792B（已拷 out/edk2-boot-gauguin-skeleton.img）；workspace/uefi-gauguin.img.gz 5,973,663B。
- 待办（上机前必须改）：a) PlatformMemoryMapLib/DeviceConfigurationMap/PlatformUtils(APSS_WDT_BASE、UART base 0xa88000→SM7225 的 0x884000? 等)/PlatformPeiLib 等仍是 sm7125 值；b) EFI_Binaries/Drivers/sm7225 是 sm7125 占位（需 SM7225 版或替代方案）；c) ACPI 仍是 miatoll 的；d) 之后可 `fastboot boot boot-gauguin.img`（或 flash boot）实测是否能出 UEFI 画面。

### 续38：UEFI P1 第二步——SM7225 内存映射/寄存器表/Pcd 换成实测值，重编成功（2026-12-20 07:4x）
- 数据来源：主线 sm6350.dtsi reserved-memory（hyp 80000000/6M、xbl_aop 80700000/1.5M、cmd_db 80860000/128K、sec_apps 808ff000/4K、smem 80900000/2M、cdsp_sec 80b00000/30M、camera 86000000/5M、npu 86500000/5M、video 86a00000/5M、cdsp 86f00000/30M、adsp 88d00000/40M、wlan 8b500000/2M、ipa_fw 8b700000/64K、ipa_gsi 8b710000/0x5400、modem 8b800000/248M、cont_splash a0000000/35M、dfps a2300000/1M、removed c0000000/0x3900000(主线) vs lagoon.dtsi 0x7b00000(vendor,采用较大者)、gpu f0d00000/4K、debug ffb00000/768K、last_log ffbc0000/256K、ramoops ffc00000/1M、cmdline ffd00000/4K、rmtfs efe01000/6M；寄存器窗口来自主线 /proc/iomem：gcc@100000、qfprom@784000、qupv3_0@800000、qupv3_1@980000、ufs@1d84000、tcsr@1f40000、audio@3200000-3400000、tlmm@33c0000/3550000/f100000、gpucc@3d90000、sdc2@8804000、llcc@9200000、usb@a600000、videocc aaf0000、camcc ad00000、mdss ae00000、dispcc af00000、pdc b290000/b490000、tsens c263000/c265000、spmi c400000、smmu 15000000、gic 17a00000/17a60000、wdt 17c10000、timer 17c20000、rsc 18200000、actpm 18300000。debug uart=uart9@98c000（geni-debug-uart）。
- 新写的 SM7225 PlatformMemoryMapLib.c（存 out/sm7225_PlatformMemoryMapLib.c）布局：0x9F8-0x9FF 沿用 sm7125 的 UEFI 工作集(cluster)；FD 载入区 0xCE000000/0x700000；DXE Heap 0xD0000000/0x1F000000（新）；其余为上面的 DDR 分区留白；备份旧文件 PlatformMemoryMapLib.c.bak-memmap-sm7125。
- sm7225.dsc Pcd 改动（备份 .bak-pcd）：PcdMipiFrameBufferAddress 0x9C000000→0xA0000000(cont_splash)；PcdUefiMemPoolBase 0xA1200000→0xD0000000；Size 0x1B700000→0x1F000000；PcdDebugUartPortBase 0xa88000→0x98c000。其余(PrePiStack 0x9FF90000、CpuVector 0x9FF8C000、GIC、timer 17/18、DeviceTreeStore 0x9DA00000、SystemMemory 0x80000000/0xFDFA0000)沿用。
- `./build.sh -d gauguin` → BUILD_RC=0 (07:47:41)，boot-gauguin.img 6,047,744B → 拷到 out/edk2-boot-gauguin-memmap.img。
- 注意：gauguin.fdf/dxe.fdf.inc 里共 122 处引用 EFI_Binaries/Drivers/sm7225/*（现为 sm7125 的 .efi/.depex 占位，含 ButtonsDxe/ClockDxe/UFSDxe/ChipInfo/SmemDxe/ScmDxe/SPMI 等）→ 真机启动前最大的待解决问题；sm7225.fdf 另有 50 处以源码 INF 构建的驱动。
- 下一步候选：①fastboot boot boot-gauguin.img 实测（看能走到哪/串口 UART 是否出日志）；②解决 SM7225 预编译 DXE 二进制来源（找 sm7225 版或找源码替代/从原厂 ABL 提取）。

### 续39：首次上机试跑 UEFI——fastboot 刷入 edk2-boot-gauguin-memmap.img（2026-12-20 08:0x）
- 用户："已进fastboot，这台只能用flash"（gauguin 不支持 fastboot boot 临时启动，只能 fastboot flash）。
- fastboot 设备：75c853cf gauguinpro。
- 操作：`fastboot erase dtbo` OKAY → `fastboot flash boot out/edk2-boot-gauguin-memmap.img`（Sending 5906 KB OKAY；Writing OKAY）→ `fastboot reboot` OKAY。
- 刷前已有可回滚备份：backup/boot_mainline_144_20261219.img（134,217,728B，= #144 主线 boot）与 out/boot-apps80-clshfsm.img（50,085,888B）。
- 镜像信息：out/edk2-boot-gauguin-memmap.img 6,047,744B，sha256 441AEE2426B9E3BECC9560E7EC436ECB6C65473123FB6EED5C568C4EAD586884（mkbootimg v1，kernel=BootShim+gzip(SM7225_UEFI.fd)+gauguin.dtb）。
- 重启后 6s/16s/26s 多次检查：fastboot devices 空、无 COM 串口、无 adb、ping 192.168.0.*** 不通、Windows PnP 无 Qualcomm/Android 设备 → 设备大概率卡在 UEFI 早期（可能死在 sm7125 占位的预编译 DXE 二进制上，无串口/屏幕输出可见）。等待用户反馈屏幕状态；若黑屏/卡死则长按电源强制重启、电源+音量下进 fastboot，刷回主线 boot-apps80-clshfsm.img 恢复。

### 续40：UEFI 首次上机出异常（ChipInfo.dll）→ 根因是内存映射未 4K 对齐导致 MMU 启用失败 → 修复重编刷入 r2（2026-12-20 07:5x）
- 用户反馈屏幕内容：": Failed to enable MMU: Invalid Parameter" + "Synchronous Exception at 0x00000000EB2D782E" + 栈：ChipInfo.dll（多个 PC）、DxeCore.dll（多个 PC）、PC 0x0000CE0028C0 / 0x0000CE008530、Recursive exception occurred while dumping the CPU state；用户已手动重启至 fastboot。
- 定位：
  - "Failed to enable MMU: %r" 来自 Silicon/Qualcomm/QcomPkg/Library/MemoryInitPeiLib/MemoryInitPeiLib.c:51（InitMmu→ArmConfigureMmu 失败，返回 EFI_INVALID_PARAMETER）。
  - ArmMmuLibCore.c 的 UpdateRegionMapping 要求 (RegionStart | RegionLength) 4KB 对齐，否则返回 EFI_INVALID_PARAMETER。
  - 用 out/uefi_check_alignment.py 查我们的 PlatformMemoryMapLib.c（87 条）：BAD ALIGN：{"IPA GSI", 0x8b710000, 0x5400}（长度非 4K 倍）、{"GPU FW", 0x8b715400, 0x2000}（地址非 4K 对齐）；另 3 处重叠：AUDIO(0x3200000+0x200000)↔TLMM(0x33c0000)、MDSS(0xae00000+0x134000)↔DISP_CC(0xaf00000)、IMEM Base(0x14680000+0x2e000)↔IMEM Cookie(0x146aa000)。条目数 87 < MAX 128 没问题。
  - 即 MMU 没开成 → 后续 DXE 里的 sm7125 预编译 ChipInfo.dll 等踩空崩溃（顶层现象）。
- 修复（out/fix_sm7225_memmap_align.py；原文件备份 PlatformMemoryMapLib.c.bak-mmu-r1）：
  - 合并 IPA GSI+GPU FW → {"IPA GSI/GPU FW", 0x8b710000, 0x8000}
  - AUDIO 0x3200000/0x200000 → 0x3200000/0x40000 + 新增 {"CODEC", 0x3370000, 0x1000}
  - MDSS 0xae00000/0x134000 → 0xae00000/0x100000（sm6350.dtsi mdss 子块到 ae90000 左右）
  - IMEM Base 0x14680000/0x2e000 → 0x2a000（结束于 0x146aa000）
  - 复核：87 条，无 BAD ALIGN、无 OVERLAP。
- 重编 `./build.sh -d gauguin` → BUILD_RC=0（07:56:54）→ 拷 out/edk2-boot-gauguin-memmap-r2.img（6,047,744B）。
- 用户已在 fastboot：75c853cf → `fastboot flash boot out/edk2-boot-gauguin-memmap-r2.img`（5906KB OKAY）→ `fastboot reboot` OKAY。
- 重启 8s 后电脑端：fastboot 空、COM 无、adb 空、ping 不通 → 等待用户反馈屏幕（是否还有异常/走到哪一步）。

### 续41：照片确认 MMU 已好、崩在 SmemDxe → 从设备 xbl 提取 lagoon 原厂 DXE 驱动替换 sm7125 占位 → 重编 r3（2026-12-20 08:0x）
- 用户发来屏幕照片（f:\下载\IMG20261220075819.jpg）：不再有 Failed to enable MMU；"Synchronous Exception at 0x00000000EB3131BE"，PC 栈全在 SmemDxe.dll (0xEB310000+0x31B8/0x1EB8/0x13B8/0x1214) 和 DxeCore.dll；Recursive exception occurred。→ r2 修复生效（MMU OK），前进到 SmemDxe（sm7125 占位二进制）崩溃。
- 社区调查：GitHub edk2-porting/edk2-msm issues #446（Can Support SM7225 gauguin?）、#354（Add support for Mi 10i gauguin）均无认领/无方案；无现成 SM7225 edk2 port。
- 方案：从设备自己的原厂固件提取 lagoon(SM7225)版 Qualcomm UEFI DXE 驱动：
  - fastboot 刷回主线 boot #144（out/boot-apps80-clshfsm.img）→ 重启 → SSH 通（192.168.0.***）。
  - 分区表：abl=sde37(2M)、ablbak=sde38；xbl=sdb1(7M)；imagefv=sde53(2M)；xbl_config=sdb2 等。
  - dump abl (2097152B, sha256 1eebcd67…)：ELF32 ARM，LOAD 段 0x9fa00000 + FV(0x3000,0x30000,FFS2,LZMA压缩) → 解出只有 LinuxLoader 应用（无驱动）。
  - dump xbl (7327744B)：ELF64 aarch64，FV 在 0x80440 起 → uefi-firmware-parser（pip install uefi_firmware 经 7897 代理）解压出 440 文件到 /home/yao14/gauguin/xbl.img_output（注 -O 参数没生效，输出到 xbl.img_output）：119 个 driver 目录，每个含 section*.pe(PE32+ AArch64 EFI driver)、section*.dxe.depex、section*.ui(UTF-16 名字)。
  - 提取到全部所需驱动：ButtonsDxe/ChipInfo/ClockDxe/CmdDbDxe/DALSys/DALTLMM/DDRInfoDxe/HALIOMMU/HWIODxeDriver/NpaDxe/PdcDxe/PlatformInfoDxeDriver/PmicDxe/RpmhDxe/SPMI/ScmDxe/ShmBridgeDxe/SmemDxe/TzDxe/UFSDxe/ULogDxe（另有 DisplayDxe/QcomChargerDxeLA/UsbConfigDxe/UsbfnDwc3Dxe/QcomBds/Fat 等未用于本次 sm7225 列表）。
  - 替换：Platform/EFI_Binaries/Drivers/sm7225 备份为 sm7225.bak-sm7125-bins；脚本 out/replace_sm7225_bins.py 按 UI 名把 21 个驱动 .efi/.depex 全部换成 lagoon 原厂版（大小有变化如 ClockDxe 278528→192512、DALSys 299008→307200），结果 OK。
- 重编 `./build.sh -d gauguin` → BUILD_RC=0（08:06:46）→ 拷 out/edk2-boot-gauguin-memmap-r3-lagoonbins.img（6,037,504B）。
- 下一步：设备进 fastboot → fastboot flash boot r3 → reboot，看能否越过 SmemDxe。

### 续42（2026-12-20 上午）用户澄清“回主线做声音、GPS那些” → GPS/GNSS 调研 + ModemManager LOC 竞态定位与修复构建 + 音频续查

**方向切换**：用户先前的“回主线把剩下的驱动先全做了”是指**主线 Linux 的声音、GPS 等硬件驱动**（不是 UEFI 驱动）。设备当前即主线 7.3.7 #144 在线（192.168.0.***，SSH OK），无需刷机；UEFI r3 仍待机（等用户回 fastboot）。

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

### 续44（2026-12-20 上午，续43之后）用户："已创建仓库 gauguin-mainline，UEFI 先别上传，VPN已重新打开" → GitHub 上传完成 + 扬声器/麦克风/摄像头/指纹继续攻（本轮先攻 CS35L41 扬声器）

**GitHub**
- 新仓库 https://github.com/yao140514/gauguin-mainline（public，sha256 对象格式，GPL-2.0 LICENSE）。镜像发布目录 `C:\Users\yao14\Documents\Trae-CN\gauguin-mainline-sha256`（原工作区 .git 为 sha1 不能直连）。
- 按用户要求 UEFI 相关全部排除（UEFI_RESEARCH.md、out/edk2_*、uefi_*、xbl/abl/efi 等 72 文件加入 .gitignore，本地保留）；CONVERSATION_LOG.md 已脱敏（140514→******、192.168.0.56→192.168.0.***）后提交；main=8e7d396（1338 文件）；README 状态表已更新（音频🚧/移动网络✅/GNSS✅/传感器✅）。
- push 方式：在镜像目录 `git -c http.proxy=http://127.0.0.1:7897 -c "http.extraHeader=Authorization: Basic $b64" push`（GH_TOKEN 来自 Windows 环境变量；VPN 7897 已重开）。

**设备状态**：主线 7.3.7 #144 在线（192.168.0.*** SSH OK，up 1:44），ModemManager active、qmi-loc-gan active（GPS 全部在跑）。/lib/modules 不存在（全内建内核）。

**扬声器（CS35L41）调研结论（静态，WSL linux-7.3.7 + ack 下游源码）**
- 硬件（下游 gauguin-sm6350.dtsi L598-640 / gauguin-pinctrl.dtsi）：i2c7(qupv3_se7 @984000, gpio27/28 qup11，与主线 qup_i2c7_default 一致) 上 2 颗 CS35L41：@0x40 扬声器（IRQ gpio12，`cirrus,right-channel-amp`），@0x41 听筒（IRQ gpio48，sound-name-prefix "RCV"；本轮先只做 @0x40 扬声器）；共享 reset gpio47（vendor active high `<&tlmm 47 0>`）；无 VA/VP supply 属性（vendor 未控供电→bootloader 常开）。
- 参数（vendor）：boost-peak-milliamp=4000、boost-ind-nanohenry=1000、boost-cap-microfarad=15、asp-sdout-hiz=1、gpio-config2 {src-select=4(推挽 INTB 低有效), output-enable}。主线 cs35l41.c 平铺属性：cirrus,boost-type=<0>（内部 boost，枚举 INT_BOOST=0）、cirrus,gpio2-src-select=<4>、cirrus,gpio2-output-enable。主线 binding 要求 VA-supply/VP-supply（devm_regulator_bulk_get 非可选）→ 计划用 regulator-fixed dummy（1.8V/3.3V）。
- 数据通路：vendorfw `dai_mi2s2`（gauguin-audio-overlay.dtsi L44-47：rx-lines=1 tx-lines=2）+ `qcom,tert-mi2s-gpios`；引脚（vendor pinctrl）：gpio72=clk(mi2s_2)、gpio74=ws(mi2s_2)、gpio73=dout、gpio60=din（函数均 mi2s_2；drive 8mA，bias-disable；clk/ws output-high）。sm6350 pinctrl 支持 mi2s_2（gpio60/72/73/74）。
- 主线链路可行性：sound/soc/qcom/sm8250.c（已打 gauguin 补丁，xiaomi,gauguin-sndcard→"sm7225"）的 sm8250_snd_startup **已含 TERTIARY_MI2S_RX 分支**（set_sysclk Q6AFE_LPASS_CLK_ID_TER_MI2S_IBIT, MI2S_BCLK_RATE=1536000, set_fmt cpu BP_FP / codec BC_FC|NB_NF|I2S）。q6afe-dai.c 已有 q6i2s_hw_params/q6i2s_set_fmt（写 i2s_cfg，sd_line_mask 来自 &q6afedai 子节点 `qcom,sd-lines`，of_q6afe_parse_dai_data L1077-1127），q6routing 有 "MultiMedia1 Mixer TERT_MI2S_RX" 与 "TERT_MI2S_RX Audio Mixer"。TERTIARY_MI2S_RX=20（dt-bindings qcom,q6dsp-lpass-ports.h，qcom,q6afe.h 转包含）。sm8250_snd_init 对非 USB/DP link 走 qcom_snd_wcd_jack_setup（*jack_setup 已 true 则直接返回 0；switch 只对 LPI_MI2S_RX_0/TX_CODEC_DMA_TX_* 调 set_jack → TERTIARY_MI2S_RX 安全）；qcom_snd_sdw_* 对非 SDW DAI 直接 return 0。
- 主线驱动状态：sound/soc/codecs/cs35l41.c（完整 ASoC 驱动，DAI "cs35l41-pcm"，1 个 DAI，component 名 "cs35l41-codec"；probe: handle_pdata(DT属性)→regulator_bulk("VA","VP")→reset-gpios(GPIOD_OUT_LOW→sleep→set 1)→OTP/DEVID/REVID→errata→otp_unpack→gpio_config→irq→set_pdata(init_boost)→get_system_name（无 ACPI 且无 cirrus,subsystem-id 时 warn 但 ret=0 不失败）→dsp_init(wm_halo_init)→注册 component；wm_adsp2_component_probe 不加载固件只隐藏 Preload pin；DAPM 直通路由 ASPRX1→PCM Source(ASP)→CLASS H→Main AMP→SPK 在）。cs35l41-i2c.c 支持 OF compatible "cirrus,cs35l41"。.config 现状：CONFIG_SND_SOC_CS35L41_I2C 未开（4602）、WM_ADSP/CS_DSP 未出现在 .config（select 会带入）。build-gauguin.sh 每次构建都用 patches/config-postmarketos-qcom-sm6350.aarch64 重生成 .config 并 ./scripts/config --enable 一串选项 → 必须把新 CONFIG 加进 build 脚本。
- 关键约束：build-gauguin.sh 在 WSL /home/yao14/gauguin/scripts/（最新 13:28 版 19184B，比工作区副本新）；patches 在 WSL /home/yao14/gauguin/patches/。DTS 补丁用 python 脚本幂等追加（参考 patch_sound_dts.py）。
- 本轮新建脚本（out/）：spk1_probe.sh(+_out.txt)、wsl_spk_static1..13.sh(+_out.txt)。关键输出：spk1_probe_out.txt（设备无任何 cs35l41/i2c7 痕迹，card0 只有 MultiMedia1）、wsl_spk_static7/8/9/12/13_out.txt（vendor 节点/主线驱动细节）。
- 下一步（进行中）：写 patches/patch_cs35l41_dts.py（fixed reg + tlmm pinctrl cs35l41/mi2s2 + &i2c7 cs35l41@40 + &q6afedai dai@14 sd-lines=0 + &sound mi2s2-playback-dai-link + &q6afe pinctrl）+ build-gauguin.sh 加 CONFIG_SND_SOC_CS35L41_I2C=y → 编 boot.img → dd 刷 boot(/dev/disk/by-partlabel/boot，回滚 backup/boot_mainline_144_20261219.img + /root/boot-sde55-backup-*) → 验证 dmesg "Cirrus Logic CS35L41"、amixer 'MultiMedia1 Mixer TERT_MI2S_RX' 1、aplay 听扬声器。

### 续45（2026-12-20 上午）扬声器 CS35L41 打通 → #145/#146/#147 三轮迭代，用户确认听到 440Hz 测试音

**结论：CS35L41 扬声器（i2c7@0x40）已出声**（TERTIARY MI2S2 数据通路 + 主线 cs35l41 驱动）。用户原话："刚才一直在响类似之前android里播放的44kz音频"。

**#145（10:04）DTS 接入 + 开驱动 → 两个发现**
- 新增 patches/patch_cs35l41_dts.py：根节点 cs35l41_va/vp（regulator-fixed 占位，vendor 未控供电=bootloader 常开）；&tlmm 加 cs35l41_rst_default(gpio47)/cs35l41_int_default(gpio12 pull-up)/tert_mi2s2_default(gpio72/74/73/60 mi2s_2, 8mA, bias-disable)；&q6afe pinctrl-0=tert_mi2s2_default；&q6afedai dai@14(0x14=20=TERTIARY_MI2S_RX) qcom,sd-lines=<0>；&i2c7 启用 + cs35l41@40（reset-gpios <&tlmm 47 GPIO_ACTIVE_HIGH>、interrupts <12 IRQ_TYPE_LEVEL_LOW>、VA/VP-supply=dummy、cirrus,boost-type=<0> 内部升压、boost-peak-milliamp=4000 / ind=1000nH / cap=15uF、asp-sdout-hiz=1、right-channel-amp、gpio2-src-select=4 + gpio2-output-enable）；&sound 加 mi2s2-playback-dai-link（cpu=&q6afedai TERTIARY_MI2S_RX、codec=&cs35l41_spk 0、platform=&q6routing）。
- build-gauguin.sh（WSL 版，备份 .bak-cs35l41-*）：2.15 段调用 DTS 补丁；config 加 --enable SND_SOC_CS35L41_I2C + 断言 CONFIG_SND_SOC_CS35L41_I2C=y / CONFIG_SND_SOC_WM_ADSP=y（select 带入 CS_DSP）。编译 CPU 侧全部 OK。
- 上机（#145，10:03:41 构建；刷机 out/boot-145-cs35l41.img sha256 884d5982…，在线 dd /dev/disk/by-partlabel/boot=/dev/sde55，备份 /root/boot-sde55-backup-cs35l41-1016-0503.img，VERIFY_OK）：
  1) `cs35l41 0-0040: CS35L41 Device ID (35A41). Expected ID 35A40` → probe -ENODEV。原因：该机是 **CS35L41LV**（vendor techpack cs35l41.h: CS35L41LV_CHIP_ID=0x35a41；vendor probe 条件 `regid != chipid_match && regid != CS35L41LV_CHIP_ID`）。
  2) codec probe 失败 → `snd-sm8250: MI2S2 Playback: codec dai not found` → 整卡 deferred → **no soundcards found**（连原 card0 都没了）。教训：新 codec 必须 probe 成功，否则整张卡不可用。

**#146（10:07）LV 兼容补丁 → probe OK，卡恢复，MI2S2 端口 prepare 成功，但 AMP 上电超时**
- 新增 patches/patch_cs35l41_lv_drv.py（幂等）：include/sound/cs35l41.h 加 `#define CS35L41LV_CHIP_ID 0x35a41`；cs35l41.c probe 条件加 `&& regid != CS35L41LV_CHIP_ID`；cs35l41_component_probe 里写 `CS35L41_BSTCVRT_VCTRL2=0x5`（vendor: BST_CTL_LIM_EN=1 + BST_CTL_SEL=01 Class H tracking，注释 "Apply to B2 chip as well"）；cs35l41-lib.c errata 未知 REVID 由 -EINVAL 改 dev_warn+return 0（实测 REVID=B2，本来就走 B2 分支）。
- 上机（#146 10:06:55，out/boot-146-cs35l41lv.img）：`cs35l41 0-0040: Cirrus Logic CS35L41 (35a41), Revision: B2`；card0 X5G 恢复；amixer 控件名是 **'TERT_MI2S_RX Audio Mixer MultiMedia1'**（不是 MultiMedia1 Mixer TERT_MI2S_RX；q6routing Q6ROUTING_RX_MIXERS(TERTIARY_MI2S_RX)）；设置后 aplay 48000 S16_LE 2ch 6s 流水：`Q6PREP id=20 start_rc=0`（0x1004 TERTIARY_MI2S_RX AFE 启动成功）、`Q6RT open port=20 path=1 rate=48000 ch=2 bits=16`、`Q6RT matrix ret=249 port=20 copps=1`（ADM 映射成功）、ASM DATA_WRITE_DONE 正常。但 AMP 上电失败：`cs35l41 0-0040: Enable(1) failed: -110` + `snd-sm8250 sound: ASoC: PRE_PMU: Main AMP event failed: -110`（cs35l41_global_enable INT_BOOST 分支写 PWR_CTRL1 GLOBAL_EN=1 后 poll IRQ1_STATUS1 PUP_DONE 100ms 超时）。
- 另：#145/#146 开机 ~11.6s 有 `q6afe-dai: fail to prepare AFE port 14` ×12（%x 打印 dai->id=20=0x14，即 TERTIARY_MI2S_RX；系用户态探测打开 MI2S2 PCM 时 hw_params/sd_line_mask 尚未就绪的 prepare 失败，不影响真实播放）。引脚 mux 实测（debugfs /sys/kernel/debug/pinctrl/f100000.pinctrl/pinmux-pins）：gpio60/72/73/74 → aprsvc:service:4:4 function mi2s_2；gpio12/47 → 0-0040 gpio。regmap debugfs 路径 `/sys/kernel/debug/regmap/0-0040/registers`（i2c adapter 号=0；格式 `%07x: %08x`；DEVID=00035a41, REVID=000000b2）。

**#147（10:10）machine 驱动补 CS35L41 PLL 参考 → AMP 上电成功 → 出声**
- 根因：CS35L41 无 MCLK 走线，PLL 未配置 → GLOBAL_EN 后 PUP_DONE 不置位。参考主线 AMD acp5x 机器驱动（sound/soc/amd/vangogh/acp5x-mach.c）：hw_params 对 CS35L41 调 `snd_soc_component_set_sysclk(comp, 0 /*CS35L41_CLKID_SCLK*/, 0, bclk=1536000, SND_SOC_CLOCK_IN)`。
- 新增 patches/patch_cs35l41_machine.py：sm8250.c sm8250_snd_startup 的 TERTIARY_MI2S_RX 分支、set_fmt(codec) 后加 `snd_soc_component_set_sysclk(codec_dai->component, 0, 0, MI2S_BCLK_RATE /*1536000*/, SNDRV_PCM_STREAM_PLAYBACK)`。
- 上机（#147 10:10:38，out/boot-147-cs35l41pll.img）：开机 `Cirrus Logic CS35L41 (35a41), Revision: B2`（仅 Subsystem ID not found 警告，正常降级）；播放 440Hz 6s：`Q6PREP id=20 start_rc=0`、Q6RT open/matrix 成功、**无 Enable failed / 无 Main AMP 错误**；regmap 播放中：PWR_CTRL1 0x0→0x1（GLOBAL_EN=1）、PWR_CTRL2 0x20→0x21、BSTCVRT_VCTRL2=0x5、SP_FORMAT=0x10180200、PLL_CLK_CTRL=0x370、IRQ1_STATUS1=0x400000；Digital PCM Volume 原 0x8000，`amixer cset 0dB` 后 0xa678（Analog PCM Volume=0，0.5dB）。
- **用户确认听到 440Hz 蜂鸣（扬声器响了）**。
- 设备端收尾：`alsactl store`（先设 'TERT_MI2S_RX Audio Mixer MultiMedia1' off 再存，避免开机 routing 竞态；Digital/Analog PCM Volume 已设 0dB 并存入 /var/lib/alsa/asound.state）；/usr/local/bin/spk-play（`spk-play file.wav`：设 RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1=0 + TERT_MI2S_RX Audio Mixer MultiMedia1=1 + aplay -D plughw:0,0）。
- 说明/限制：播放器/PulseAudio 默认输出仍走旧路径（且 WCD9370 耳机路径无声旧问题未解）；目前需 spk-play 或手工设 mixer 才能从扬声器出声；听筒 CS35L41@0x41（IRQ gpio48，sound-name-prefix RCV）未接入。
- 新增/修改文件：patches/patch_cs35l41_{dts,lv_drv,machine}.py、scripts/build-gauguin.sh（WSL 版同步回工作区）、out/boot-{145-cs35l41,146-cs35l41lv,147-cs35l41pll}.img、out/spk*.sh 及 *_out*.txt。WSL 内核树备份：dts.bak-cs35l41-、cs35l41.c.bak-cs35l41-lv-1220-100640、cs35l41-lib.c.bak-*、sm8250.c.bak-cs35l41m-1220-101020、build-gauguin.sh.bak-cs35l41-*/.bak-cs35l41lv-*/.bak-cs35l41m-*。
- 下一步：麦克风（TX：arecord EIO / ADC2 / SWR2；见 TX_VOICE_RESEARCH_LOG.md）→ 摄像头（camss DTS + OV8856）→ 指纹（Goodix/FPC）；顺便：听筒、耳机无声旧问题待解；提交 GitHub（工作区+sha256 镜像仓库）。

### 续46（2026-12-20 上午）用户反馈"屏幕一直在报错"（照片显示 tty0 console 刷屏）→ 根因是 wdt-feed 刷屏 + phosh 启动竞态（传感器未就绪）；已全部修复

- 照片内容：kernel console（tty0）滚屏 `watchdog: watchdog0: watchdog did not stop!`（每 2s 两条）+ 偶发 `ath10k_snoc ... chan info: invalid frequency 0`（老噪声）。
- 检查发现系统其实在跑（#147），但 **phosh 起不来在循环失败**：`phosh.service: start-pre operation timed out`（restart counter 7）；Session(tty7) leader 是 `/bin/bash /usr/local/bin/wait-iio-accel`。
  - 链路：wait-iio-accel 轮询 `net.hadess.SensorProxy.HasAccelerometer=b true`（phosh.service.d/wait-iio.conf），而 iio-sensor-proxy 05:08:36 启动后 05:09:07 报 `'registry' sensor timed out after 30s, is hexagonrpcd running?` → HasAccelerometer=false → wait-iio-accel 等 80s > phosh TimeoutStartSec=30 → 被杀重启死循环；屏幕停在 tty0 console。
  - 传感器本身没坏：`ssccli --sensor accelerometer` 正常（X≈0.03 Y≈0.23 Z≈9.72 m/s²）；hexagonrpcd-adsp-sensorspd 首次 05:08:33 因 /dev/fastrpc-adsp 不存在 exit 4 后 3s 重试成功；其大量 `Could not open /mnt/vendor/persist/sensors/registry/...` 是写 persist 告警（/mnt/vendor/persist 不存在），非致命。→ 开机竞态（同续28 的旋转问题，iio-sensor-proxy 超时后不重试）。
- **watchdog 刷屏根因**：`/etc/systemd/system/wdt-feed.service` 用 `while true; do echo 1 > /dev/watchdog; sleep 2; done`（每 2s open→write→close）；close 时 watchdog 核心 stop 硬件失败（qcom-wdt 不能停）→ 打印 "watchdog did not stop!"。改为保持 fd：
  `ExecStart=/bin/sh -c 'exec 3>/dev/watchdog; while true; do echo 1 >&3; sleep 2; done'`（备份 wdt-feed.service.bak-*）→ daemon-reload + restart → dmesg 最后一条 watchdog 停在 329s，刷屏消失（仍每隔 10min 喂狗，systemd RebootWatchdogUSec=10min 无关）。
- **修复动作（设备端，已生效）**：
  1. `systemctl restart iio-sensor-proxy` → HasAccelerometer=b true；`systemctl reset-failed phosh; systemctl restart phosh` → phosh active（session 48 gauguin seat0 tty7 active）→ 屏幕应回图形界面。
  2. wdt-feed.service 改 fd 常开（如上）。
  3. 防呆：新增 `/usr/local/bin/wait-ssc`（`timeout 6 ssccli --sensor accelerometer 2>/dev/null | grep -q "Accelerometer sensor measurement"`，30 次×1s）并加 `iio-sensor-proxy.service.d/after-hexagon.conf` 的 `[Service] ExecStartPre=/usr/local/bin/wait-ssc`；`phosh.service.d/wait-iio.conf` 加 `TimeoutStartSec=120`。踩坑：第一版 wait-ssc 用 `timeout 5 ssccli >/dev/null`（无 grep）——ssccli 流式输出不自行退出，被 timeout 杀返回 124 → 判定永远失败 → iio-sensor-proxy 卡 210s 超时 failed；已改 grep 版并验证 restart iio-sensor-proxy 快速 active + HasAccelerometer=true。
- 同步：rootfs 树 `/home/yao14/gauguin/ubuntu/root/` 已同步（wait-ssc、spk-play、wdt-feed.service、after-hexagon.conf、wait-iio.conf、asound.state）SYNC_OK；工作区 out/ 备份 out/wait-ssc、out/spk-play、out/wdt-feed.service、out/after-hexagon.conf、out/wait-iio.conf、out/sys_state_chk1..5.sh、out/sys_fix1..5.sh、out/sync_rootfs_after_spk.sh。
- 说明：phosh 当前 active；如屏幕仍停在文本 console 按一次电源键/切 vt 即可（chvt 7 已由 drop-in 处理）。

### 续47（2026-12-20）用户问"为什么感觉用 apt 这么慢" → 设备 DNS 是 WSL 残留坏配置 + arm64 用错 ubuntu 源路径；已修复

- 设备（gauguin）实测：`/etc/resolv.conf` 是 rootfs 继承的 WSL 自动生成文件（`nameserver 10.255.255.254`、`search 192.168.1.1`）→ 设备上该 DNS 不可达：`getent hosts mirrors.tuna.tsinghua.edu.cn` 超时（rc=124）→ apt 每个域名解析都卡到超时，所以极慢（同时 NM 记录的 wlan0 DNS 192.168.0.1/223.5.5.5 没被应用）。外网 IP 层是通的（ping 223.5.5.5 27ms）。
- 修复 1（DNS）：备份 resolv.conf.bak-wsl-*；写 `nameserver 223.5.5.5` + `nameserver 192.168.0.1` → getent 31ms。
- 修复 2（apt 源，arm64 需 ubuntu-ports）：`/etc/apt/sources.list.d/ubuntu.sources` URIs 原为 `https://mirrors.tuna.tsinghua.edu.cn/ubuntu/`（x86 仓库）→ 报 `.../ubuntu/dists/noble/main/binary-arm64/Packages 404`；改 `https://mirrors.tuna.tsinghua.edu.cn/ubuntu-ports/`（备份 ubuntu.sources.bak-*）→ `apt-get update` rc=0、1 秒（前一轮曾 3s 抓 6.9MB 但 404）；下载速度约 2MB/s（1985 kB/s）。
- 持久化：已同步到 rootfs 树 `/home/yao14/gauguin/ubuntu/root/etc/{resolv.conf,apt/sources.list.d/ubuntu.sources}`（SYNC_APT_OK），工作区备份 out/resolv.conf.device、out/ubuntu.sources.device、out/apt_slow_chk_dev*.sh、out/apt_fix_dev*.sh、out/sync_rootfs_apt.sh。
- 备注：WSL 侧到 tuna 速度正常（走代理 0.49s / 不走 0.32s）；用户若指 WSL 内 apt 慢，多因 http_proxy=127.0.0.1:7897（VPN）环境变量让 apt 走代理，可 `sudo env -u http_proxy -u https_proxy apt-get ...` 对比。

### 续48（2026-12-20）用户重启后要求"重新配置扬声器路由"→ 重设 + 做成开机自动服务（spk-route.service）

- 重启后确认：TERT_MI2S_RX Audio Mixer MultiMedia1 被恢复为 off → 重设（RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1=off、TERT_MI2S_RX Audio Mixer MultiMedia1=on、Digital PCM Volume 0dB、Analog PCM Volume 0.5dB）。
- 持久化：新增 `/usr/local/bin/spk-route-on.sh`（循环最多 90s 等 card0 的 'TERT_MI2S_RX Audio Mixer MultiMedia1' 控件出现 + sleep 2 后设置上述 mixer/增益）+ `/etc/systemd/system/spk-route.service`（Type=oneshot，After=multi-user.target，WantedBy=multi-user.target，RemainAfterExit=yes），enable 并 `systemctl start` 验证（TERT on / RX off）。之后每次开机自动生效，不再需要手动重设。
- 本次重启（#147 第二轮开机）phosh / iio-sensor-proxy / hexagonrpcd-adsp-sensorspd 全部 active、`HasAccelerometer=b true` → 续46 的 wait-ssc + phosh TimeoutStartSec=120 防呆生效，没再出现 phosh 卡启动。
- 同步：rootfs 树（SYNC_SPKROUTE_OK：spk-route-on.sh、spk-route.service、multi-user.target.wants 链接）；工作区 out/spk-route-on.sh、out/spk-route.service、out/spk_on_dev.sh、out/spk_route_install.sh、out/sync_rootfs_spkroute.sh；GitHub push。

### 续49（2026-12-20 中午）麦克风 TX 攻坚：#148 修 DTS audio-routing 错位 → DAPM 全链上电成功；根因收敛到 SWR 主控 "read enable valid mismatch"（与耳机无声同源）

- 定位（tx5 实测录音中 DAPM）：txmacro 侧 TX SWR_ADC2 等 On，但 **codec 侧 ADC2/ADC2_OUTPUT/MIC BIAS3 全 Off** → DTS audio-routing 写的是 "TX SWR_ADC1", "ADC2_OUTPUT"（错位），vendor 同款是 "TX SWR_ADC2", "ADC2_OUTPUT"。
- 新增 patches/patch_tx_routing.py（幂等：修 "TX SWR_ADC1","ADC2_OUTPUT"→"TX SWR_ADC2","ADC2_OUTPUT"）+ build-gauguin.sh 2.15 段加调用 → #148（11:06 构建，out/boot-148-txrouting.img，已刷入设备，SSH 在线）。
- #148 验证（tx6/tx7/tx8/tx10/tx11/tx13 脚本 + out/tx*_out.txt）：
  - 设 mixer（RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1=0；ADC2_MIXER Switch=1；ADC2 MUX=INP3；TX DEC1 MUX=SWR_MIC；TX SMIC MUX1=ADC2；TX_AIF1_CAP Mixer DEC1=1；ADC2 Switch=1；ADC2 Volume=10；MultiMedia1 Mixer TX_CODEC_DMA_TX_3=1）后录音 0.12-0.3s 抓 DAPM：**全链 On**（txmacro TX_AIF1 CAP / TX_SWR_CLK / TX_MCLK / TX DEC1 MUX / TX SMIC MUX1 / TX SWR_ADC2；codec ADC2_OUTPUT / ADC2_MIXER / ADC2 / MIC BIAS3 / AMIC3）。
  - SWR 全链：`WCDHWP is_tx=1 active_ports=1 ch_count=2`（port[0] num=2 ch_mask=0x1）→ `SPA ... m_port_map=2 pn=2` → `SPA add_master ret=0 nports=1` → master port2 使能（0x1224: 0x101→0x1000101，EN_CHAN=1）→ slave DP2 CHANNELEN 0x220/0x230: 0→1；Q6PREP id=120 rc=0；Q6RT open port=120 path=2 + matrix copps=1；ASM RUN 0x1008 正常。
  - **still EIO**：strace 显示 PREPARE 后 31ms 第一次 READI_FRAMES 直接 -EIO → 内核 pcm_lib.c:2027 wait_for_avail 超时（capture read timeout）；0x100a READ_DONE×8 只在 arecord 退出/关闭时才出现（DSP 在等待 AFE 数据）。
  - SWR2 master 中断状态 0x200=0x200 = **BIT9 SWRM_INTERRUPT_STATUS_READ_EN_RD_VALID_MISMATCH**（qcom.c 打印 "SWR read enable valid mismatch" 后屏蔽该中断；vendor 同样处理）。
  - 寄存器对比（idle vs during；master-3-0/qualcomm-registers）：仅 0x200（int）、0x1100（0→1）、0x1224（port2 PORT_CTRL）变化；SWRTP-HCTRL 写 value=0xf0 但 0x1234/0x1274 读回 0（上轮已见）；FRAME_CTRL 0x101c=0x0f（row_idx=1 col_idx=7 ssp=0）、0x1044 MCP_BUS_CTRL=0、0x1054 PCM 端口寄存器=0、0x1048=0x3fff00。
  - 静态对比 vendor（techpack/audio/soc/swr-mstr-ctrl.c）：vendor swrm_slvdev_datapath_control 在使能 WCD 数据通路时：mclk native → 64×16 frame（frame_sync 3675Hz）、否则 50×16（4000Hz）；计算 ssp_period=(bus_clk*2)/(row*col*frame_sync)；**写 FRAME_CTRL 含 CLK_DIV_VALUE 字段（BMSK 0x700 SHIFT 8；swrm_get_clk_div: mclk/bus_clk=32→5,16→4,8→3,4→2,2→1）**；enable_bank_switch；swrm_copy_data_port_config（DIN_DPn_PCM_PORT_CTRL 0x1054+0x100*(n-1) 等）配置 PCM 数据端口。主线 qcom.c 目前没有 CLK_DIV_VALUE 与 PCM 数据端口配置，后续从对齐 vendor datapath_control 入手。
- 备注：采样率限制已知（q6asm_fes 等）；本次未改 q6asm/q6routing。设备状态：#148 运行中；spk-route.service 开机正常把 TERT_MI2S_RX Audio Mixer MultiMedia1 置 on（重启后验证）。

### 续50（2026-12-20 中午）设备磁盘被"装浏览器"撑满 100% → 清理修复；安装用户提供的 Thorium 浏览器 AppImage

- 用户反馈"apt 太慢/浏览器安装太慢"的另一个根因：**根分区 4.4G 用满（0 可用）**，dpkg 在解包 `chromium-browser_2:1snap1-0ubuntu2_arm64.deb` 的 preinst（snap 壳，试图连 snap store）原地卡死（进程 2947/3023/3040/3052 自 10:42）。占用大头：/root 992M（旧 boot 备份/镜像 9 个）、/var/lib/snapd 685M（chromium snap 下载缓存 513M+snaps 170M）、/var/log/journal 193M、/var/cache/apt 232M。
- 清理（out/disk_chk*.sh / disk_clean*.sh）：删 8 个旧 boot img/备份（保留 /root/boot-sde55-backup-cs35l41-1016-0508.img）；journalctl --vacuum-size=30M（-162M）；清 apt archives（留 chromium deb）；kill -9 卡死 apt/dpkg；`dpkg --remove --force-remove-reinstreq chromium-browser`（dpkg --audit 清空）；磁盘 → 3.3G/4.4G（~875M 可用）。另发现盘满期间 /etc/systemd/system/wdt-feed.service 被写坏回退到旧版（mtime 1970）→ watchdog 刷屏复发 → 重写 fd 常开版（wdt_fix_again.sh）并 restart。
- Thorium：用户附件 Thorium_Browser_158.0.8127.41_arm64.AppImage（277,277,192B）→ 上传到 /opt/thorium/Thorium.AppImage（chmod 755）；`apt-get install -y libfuse2t64`（提供 libfuse.so.2，AppImage FUSE 挂载必需）；`--version` 输出 "Thorium 158.0.8127.41"；创建 /usr/local/bin/thorium（exec AppImage --no-sandbox --ozone-platform-hint=auto "$@"）与 /usr/share/applications/thorium-browser.desktop（Name=Thorium Browser）；图标 .DirIcon 未提取到（不影响）；gauguin 用户 headless 冒烟 `--headless --disable-gpu --dump-dom about:blank` 输出 `<html>...</html>` 通过；Xwayland 存在。磁盘剩 ~424M（90%）。建议装卸或大操作前先清空间。

### 续51（2026-12-20 中午）用户问"data不是有100多GB吗" → 根文件系统在线扩容：4.4G(91%) → 106G(4%，98G 可用)

- 原因：userdata 分区（/dev/sda35，by-partlabel/userdata）物理大小 114,919,714,816 B（≈107GiB），但之前刷入的 rootfs 镜像（4608MiB）里 ext4 只格式化了 4.5GB（Block count 1,179,648 × 4K）。剩余空间未被文件系统使用。
- 操作：`resize2fs /dev/sda35`（在线扩容，fs state clean、resize_inode 特性支持；输出 "Filesystem at /dev/sda35 is mounted on /; on-line resizing required / old_desc_blocks=1, new_desc_blocks=14 / now 28056571 (4k) blocks long"）→ df: 106G 总量、3.8G 已用、98G 可用（4%）。
- 脚本：out/grow_pre.sh（检查）、out/grow_do.sh（扩容）。备注：以后若重刷 4608MiB rootfs 镜像，刷完需再跑一次 resize2fs /dev/sda35。

### 续52（2026-12-20 中午）用户反馈"放歌没声音" → 根因：wireplumber 只有 Dummy Output（ALSA card0 没生成 Sink）+ TERT mixer 被 asound.state 恢复为 off；已修

- 诊断（out/spkchk*.sh / wait_and_chk.sh / fix_wp*.sh）：
  - 设备 11:48、11:51 重启两次；spk-route.service 两次都 Finished，但 11:51 重启后 TERT_MI2S_RX Audio Mixer MultiMedia1=off、RX_CODEC_DMA_RX_0 Audio Mixer MultiMedia1=off（被 alsa 状态恢复/时序覆盖）。
  - journal：`MultiMedia1: ASoC: no backend DAIs enabled for MultiMedia1, possibly missing ALSA mixer-based routing or UCM profile`（11:51:32 wireplumber 探测时 mixer 全 off）。
  - `wpctl status`（as gauguin, XDG_RUNTIME_DIR=/run/user/1000）：Devices: Built-in Audio [alsa]（39/37，无 profile）；Sinks 只有 `Dummy Output`（auto_null）；Firefox 音频流输出到 Dummy Output。即使先设 TERT mixer=on 再重启 wireplumber，仍然只有 Dummy Output → pipewire 的 ALSA acp 路径一直没产出可用 Sink（历史遗留，与耳机/扬声器无声叠加）。
- 修复：新增 PipeWire 配置直连 ALSA PCM：
  /etc/pipewire/pipewire.conf.d/70-gauguin-alsa-sink.conf
  ```
  context.objects = [ { factory = adapter
      args = { factory.name = api.alsa.pcm.sink; node.name = "alsa_out";
               node.description = "Gauguin Speaker (ALSA hw:0,0)"; media.class = Audio/Sink;
               api.alsa.path = "hw:0,0"; audio.format = S16LE; audio.rate = 48000;
               audio.channels = 2; api.alsa.headroom = 0 } } ]
  ```
  重启 pipewire/pipewire-pulse/wireplumber（user units）→ `wpctl status` Sinks: `* 31. Gauguin Speaker (ALSA hw:0,0) [vol: 1.00]`（默认 sink）。
- 验证：`su gauguin ... pw-play /tmp/t440.wav`（3s 440Hz）→ dmesg `Q6PREP id=20 start_rc=0` + `Q6RT open port=20 path=1 rate=48000 ch=2 bits=16` + `Q6EV op=0x1008`（走 TERT MI2S2 → CS35L41 扬声器）。
- 持久化：`alsactl store`（当前 TERT=true、RX=false、Digital PCM 0dB、Analog PCM 0.5dB → /var/lib/alsa/asound.state 已更新）；/usr/local/bin/spk-route-on.sh 去掉 `sleep 2`；/etc/systemd/system/spk-route.service 增加 `Before=phosh.service`（确保 phosh/pipewire 在 mixer 就绪后启动）；已同步 rootfs 树（64-70-gauguin-alsa-sink.conf、spk-route-on.sh、spk-route.service、asound.state）SYNC_PW_OK；工作区备份 out/70-gauguin-alsa-sink.conf、out/spk-route-on.sh、out/spk-route.service 及 spkchk*.sh / wait_and_chk.sh / fix_wp*.sh / pwplay_test.sh / fix_persist.sh / sync_rootfs_pw.sh。
- 备注：Firefox 之前是以 Dummy 为默认输出启动的，重开/直接在音量里选 "Gauguin Speaker (ALSA hw:0,0)" 即可；重启后配置仍在（如需验证：reboot → wpctl status 直接有该 Sink、mixer on）。

### 续53（2026-12-26）用户"还是没声音" → 根因：CS35L41 'Digital PCM Volume' 为 0（=mute 静音）→ 改 raw 817（0dB）出声；用户确认"有声音"

- 排查（out/diag_spk_now.sh、diag2-5.sh、test_play1.sh、spk_volchk.sh、spk_vol2.sh、spk_vol3.sh、spk_vol4_store.sh）：
  - 设备 13:38 重启（#148）。wpctl：默认 Sink "Gauguin Speaker (ALSA hw:0,0)" 存在（70-gauguin-alsa-sink.conf 持久生效）；mixer TERT=on、RX_CODEC_DMA_RX_0 又为 on；dmesg 有 20 次 `qcom-q6afe: Invalid Channel mode` + `fail to prepare AFE port 14`（pipewire 探测以 >2ch 打开 TERT_MI2S_RX 失败，无害）；watchdog 刷屏复发（wdt-feed.service 又变回 182B 旧版 mtime 1970，/usr/lib 无同名文件，bak2-1220-110603 为 0 字节）。
  - aplay -D plughw:0,0 /tmp/t440.wav：rc=0；Q6PREP id=20 rc=0、Q6RT open port=20 path=1 ch=2 bits=16、matrix 成功、Q6EV 0x1008 + 周期 0x1009（数据流正常）；DAPM：TERT_MI2S_RX On、cs35l41 AMP Playback On、ASPRX1 On、CLASS H On；f100000.pinctrl pin 60/72/73/74 = mi2s_2（aprsvc:service:4:4）✓；CS35L41 regmap 播放前后变化（PWR_CTRL1 0→1、0x4308 0→0x000a000a 等）→ 通路正常。
  - `amixer -c 0 cget name='Digital PCM Volume'`：raw **0**；dBscale：rangemin=0 → -99999.99dB **mute=1**；1..913 → -102.00..+12.00dB（控件定义在 sound/soc/codecs/cs35l41.c:330 SOC_SINGLE_SX_TLV）。asound.state 里该控件 value 0（12/20 fix_persist 的 `amixer cset 0dB` 并未生效，存了 0）→ 开机静音。
  - `amixer cset name='Digital PCM Volume' 0dB` 对该 SX_TLV 控件不生效（values 仍 0）；改设 raw：`amixer -c 0 cset name='Digital PCM Volume' 817`（=0dB）→ values=817，播放时 cs35l41 0x4308 0x000a000a→0x000c000c → **用户确认"有声音"** ✓。
- 持久化：`alsactl store` → asound.state：Digital PCM Volume=817、TERT=true、RX=false（grep 验证）；/usr/local/bin/spk-route-on.sh 音量行改为 raw 817；wdt-feed.service 重写 fd 常开版（193B，12/26 14:02，备份 wdt-feed.service.bak-old-1226-*；`systemctl daemon-reload && restart`，PID 6424 命令行 `exec 3>/dev/watchdog` 确认；刷屏停）。
- 已同步 rootfs 树（SYNC_FINAL_OK）：70-gauguin-alsa-sink.conf、spk-route-on.sh、spk-route.service、wdt-feed.service、asound.state；工作区 out/ 备份同名文件 + 诊断脚本。
- 备注：Firefox/Thorium 放歌可再确认（默认 sink = Gauguin Speaker；音量可调 amixer Digital PCM Volume 817(0dB)~913(+12dB)，别过载）。下一步继续：麦克风(SWR2 read-enable-mismatch/CLK_DIV)、摄像头、指纹。

### 续54（2026-12-26 下午）用户"已有声"；随后"又没声（没重启）"= TX 测试关了 TERT mixer 没恢复（已修）；并开始"完整上传 GitHub"（Release snapshot-20261226 + 源码 tar + 复现文档 + 待 rootfs img）

- 又没声原因：txnow.sh 里 `amixer cset 'TERT_MI2S_RX Audio Mixer MultiMedia1' 0`（为测 TX）后没恢复（RX_CODEC 也 0）→ MultiMedia1 无 BE。spk_restore.sh 设回 TERT=1/RX_CODEC=0（Digital PCM Volume 817 仍在）→ 恢复。教训：TX 测试脚本结束必须恢复 `TERT_MI2S_RX Audio Mixer MultiMedia1 1`。
- 上传准备（用户要求：设备 data→提取 img 并去密码、boot、复现文档、完整源码可直接克隆编译）：
  - 设备清理+去密码（out/img_step1_clean.sh，原文件备份到 /tmp/imgkeep）：apt-get clean；rm /var/lib/apt/lists/* /var/lib/snapd/* /var/cache/fwupd/* /home/gauguin/.cache/* /var/crash/*；journal vacuum 20M；删 /root/boot-sde55-backup-cs35l41-1016-0508.img、/root/boot-cs35l41.img、/root/boot-sde55-backup-cs35l41-1220-1107.img → df 4.7G/106G（97G 可用）。去密码：/etc/shadow 中 root/gauguin 密码字段清空（passlen=0）；删 /etc/NetworkManager/system-connections/*.nmconnection（WiFi psk）；删 /root/.ssh（含 authorized_keys）、/root/.bash_history；/etc/ssh/sshd_config 追加 PermitEmptyPasswords yes。
  - **失误/副作用**：删 authorized_keys + 清空密码后，运行中的 sshd 仍是旧配置（PermitEmptyPasswords no，未 reload）→ 空密码 SSH 被拒（pty 试过：Permission denied）；adb devices 空（adbd 未起/USB 未连）→ 目前 SSH/ADB 均进不去。需用户重启设备（使 sshd 读新配置、空密码可登）后在手机屏幕重新连 WiFi（NM 配置已删不会自动连）。
  - 内核源码打包：WSL `make -C linux-7.3.7 ARCH=arm64 mrproper`（6.1G→1.8G）→ 还原 .config → `tar -czf out/linux-7.3.7-gauguin-src.tar.gz linux-7.3.7` → **263.9MB**，sha256 f342ef9420bb7e3cb02f0dbbd767971d549ed540005e36c51c3849719da7be8f（out/pack_src.sh）。
  - GitHub：创建 Release **snapshot-20261226**（id 498109767，https://github.com/yao140514/gauguin-mainline/releases/tag/snapshot-20261226）；上传 linux-7.3.7-gauguin-src.tar.gz（后台进行）。
  - 文档：新增 **REPRODUCE.md**（结构/编译/刷机/rootfs 镜像说明/状态/排查）；README.md 更新（boot/、REPRODUCE.md、Release 段、CS35L41 音量 mute 坑说明）；boot/boot-148-txrouting.img 入 repo（boot/ 不受 out/*.img ignore 影响）。
  - 工具：out/empty_ssh.py（pty 空密码 ssh 尝试）、out/imgprep_scan*.sh、out/txnow.sh（注意其关 TERT mixer 无恢复）、out/spk_restore.sh、out/wsl_static19-23*.sh。
- **待办（等用户重启+重连 WiFi）**：pty 空密码 ssh 登录 → 恢复 /root/.ssh/authorized_keys（用 WSL 公钥）→ 备份新的 NM 配置到 /tmp → 删 NM（若需）→ `sync; e2image -ra /dev/sda35 /home/gauguin/rootfs.img` → `ssh ... 'gzip -1 -c /home/gauguin/rootfs.img' > out/gauguin-rootfs-20261226.img.gz` → 上传 Release asset → 更新 REPRODUCE/README（sha256）→ 清设备临时 img。

### 续55（2026-12-26 14:0x~15:2x）恢复 SSH/WiFi 静态 IP/密码 + 设备卡死与 Watchdog + rootfs 提取改用 rsync

- 用户："等会把wifi固定192.168.0.***ip和密码、ssh密码登录恢复"；"怎么重启了"；"wifi会自动连，但是ip会变，现在是192.168.0.***"
- 去密码后 SSH 被锁：删 /root/.ssh/authorized_keys + 清空密码，运行中 sshd 仍 PermitEmptyPasswords no → 空密码拒绝；adb 无设备 → 请用户重启；重启后 IP 变 (.45/.46/.47) → out/empty_ssh.py（pty 空密码）登录写回 WSL id_ed25519 公钥（103B）→ KEYSSH_OK
- 恢复配置（out/do_recover.sh）：
  - netplan `/etc/netplan/90-NM-0f68e700-...yaml` 写静态 192.168.0.***（gw 192.168.0.1、dns 192.168.0.1、wlan0）→ netplan apply np_rc=0
  - root/gauguin 密码设回 ******（yescrypt $y$ hash）；PermitEmptyPasswords no、PasswordAuthentication yes、PermitRootLogin yes；sshd reload；key + 密码均可登录
- wdt-feed.service 每次重启回退成 182B 旧版（mtime 1970-01-01 08:00、inode 1157），旧版每 2s `echo 1 > /dev/watchdog`（open/write/close）→ dmesg 每 2s 两条 `watchdog0: watchdog did not stop!` 刷屏，且 close 会让 watchdog 不超时；15:14 重写 fd 常开版（`exec 3>/dev/watchdog; while true; do echo 1 >&3; sleep 2; done`）+ `chattr +i` 锁定 + daemon-reload/restart → 刷屏停止（uptime 153s 后无新消息），进程 2463 fd 常开。回退原因未明（/etc/systemd/system 下有多个 .bak），后续重启要检查锁定是否保住
- 设备卡死/重启调查（未定论）：
  - 14:27:49 rcu_preempt detected stalls (CPU6)；14:42:35 CPU idle backtrace 后无日志；14:49:57 重启（第一次 tar 拉取中）
  - e2image `-raf` 在挂载中 rootfs 写 4.7G 稀疏文件 → IO 卡死、SSH banner 超时、stall → 重启；残留 rootfs.img（1.2G）删除；放弃 e2image
  - tar 流拉取两次都在输出 ~1.2GB 处卡死（14:47→14:49:57 重启；14:58:19→15:00:42 停止、设备挂、15:1x 才恢复/重启；大小 1,236,008,960 / 1,202,454,694 B）→ 疑似重 IO 读诱发 UFS/调度 stall；旧版 wdt 可能让看门狗变成"不超时"。pull_rootfs2 漏重定向导致数据写进 pull_rootfs2.log，损坏日志已删
  - 15:12 设备恢复（up 1 min）；pstore 空；dmesg 全新；wdt-feed 已回退旧版并刷屏 → 已重写锁定（见上）
- 新方案（rsync，限速可续传）：设备 apt-get update（30.4MB/43s，清华 ubuntu-ports 源正常；mozilla list 重复警告）并安装 rsync 3.2.7
  - out/rsync_rootfs.sh：`rsync -aH --numeric-ids --partial -v --stats` over ssh（ServerAliveInterval=15），远端 `nice -n 19 ionice -c 3 rsync --bwlimit=2500`；排除 /proc /sys /dev /run /tmp /mnt /media /lost+found /etc/shadow /etc/netplan /etc/NetworkManager/system-connections /root/.ssh；循环最多 10 次（rc 0/24 算成功）；日志 /home/yao14/gauguin/tmp/rsync_root.log；目的 /home/yao14/gauguin/tmp/rootfs_unpack；15:1x 后台启动
- 设备大文件参考：/opt/thorium/Thorium.AppImage 277MB、/usr/lib/firefox/libxul.so 175MB、libLLVM.so.20.1 139MB、libQt5WebEngineCore 125MB、libLLVM-17 120MB、libwebkit2gtk 98MB、/home/gauguin/Downloads 3 个 91MB 同名 flac（重复）、firefox omni.ja 50/56MB；/usr 3.5G，/home 493M，/opt 293M，/var 205M
- 待办：rsync 完成 → 校验 → build_rootfs_img.sh 重建 ext4 镜像（注入空密码 shadow、删 ssh/netplan/NM）→ gzip → 上传 Release snapshot-20261226 → 更新 REPRODUCE/README/GitHub 并 push

### 续56（2026-12-26 15:15~15:55）rsync 提取 rootfs 又一次在 ~2.5GB 处卡死设备（libxul.so）

- rsync 修正（out/rsync_rootfs.sh）：普通用户 rsync 无法保留属主（-a 的 -o/-g 失效，rootfs 所有文件会变成 uid 1000 不可用）→ 停止并清空重来，改用 `sudo nice -n 10 rsync`，为 /root/.ssh 安装 WSL 公钥对应的 id_ed25519（411B），ssh -i 指定；其余参数：-aH --numeric-ids --partial -v --stats、远端 nice -n 19 ionice -c 3、--bwlimit=2500；排除 /proc /sys /dev /run /tmp /mnt /media /lost+found /etc/shadow /etc/netplan /etc/NetworkManager/system-connections /root/.ssh；循环 10 次
- 15:16:35 启动；实测 2584KB/s（达到 bwlimit）；设备稳定（uptime/dmesg 无异常）；约 15:22 进度 948M，15:27 1541M，15:33 2505M 到 /usr/lib/firefox/libxul.so
- **15:33 卡死复现**：rsync 临时文件 `.libxul.so.GNkDHf` 停在 28,049,408 字节（15:33）；SSH banner 超时，ping 通；与之前两次 tar 流拉取卡在 ~1.2GB(gz) 输出处的现象/数据位置一致 → 强证据：读取到该位置（/usr/lib/firefox/libxul.so 或累计 ~2.5GB 读取）触发设备卡死（之前 e2image 大 IO 也出现 rcu stall）
- 15:35~15:51 设备一直未恢复（这次 wdt-feed 是 15:14 写入的 fd 常开版+chattr +i；15:00 那次是回退的旧版，卡死后约 12 分钟自行恢复重启）→ 可能 fd 常开版在部分 CPU stall 时仍能喂狗不再复位，或卡死更深；需要用户长按电源硬重启
- 已停止 rsync 重试循环（out/stop_rsync_keep.sh：pkill rsync_rootfs.sh / rsync -aH），**保留已拉取 2525MB** 于 /home/yao14/gauguin/tmp/rootfs_unpack（含 partial .libxul.so）
- 环境注意：WSL 在 C:（vhdx），C: 仅剩 ~13G；F: 1.1T 空闲可写（/mnt/f）；nproc=18；xz 5.2.5 / zstd 可用；out/build_rootfs_img2.sh 已改为输出 img 与 xz 到 /mnt/f（mkfs.ext4 -d 5.5G、xz -T0 -6 > gauguin-rootfs-20261226.img.xz），避免撑爆 C:
- 重启后计划：1) 检查 wdt-feed 是否保住（chattr +i）；2) 诊断 /usr/lib/firefox/libxul.so：dpkg -S / dpkg -l firefox / /var/cache/apt/archives，及 dd 读该文件 26-34MiB 区域验证是否特定文件挂死；3) rsync 排除该文件继续拉取其余部分；若确为该文件读挂，从匹配版本 firefox deb 提取 libxul.so（mozilla apt 源）；4) 完成 → 注入 clean shadow → 建 img → xz → 上传 Release snapshot-20261226 → 更新 REPRODUCE/README/GitHub

### 续57（2026-12-26 16:05~16:50）重启后避开 libxul.so 完成 rsync、构建 rootfs 镜像并开始上传

- 16:05 用户硬重启设备恢复（16:08 SSH OK）；wdt-feed 保持 fd 常开版（chattr +i 生效，进程 763）；dmesg 见一次 `ASoC error (-22) ... TERT_MI2S_RX prepare`（83s，留意扬声器）
- Firefox 包：`firefox 162.0.1~build1`（packages.mozilla.org 源），`/usr/lib/firefox/libxul.so` 175,418,784 B、mtime 12-14 23:49
  - 设备 `apt-get download firefox=162.0.1~build1` 失败：读 5.8MB 后 `read (5: 输入/输出错误)`——设备 WiFi 到 packages.mozilla.org 不稳；半成品 /root/fxdl 已删
  - 改 Windows 主机下载：直连仅 ~30-100KB/s；走本地代理 `http://127.0.0.1:7897` 471KB/s，断点续传成功 → `F:\firefox_162.0.1_arm64.deb` 85,449,380 B
  - WSL `dpkg-deb -x` 解出 libxul.so：175,418,784 B（与设备一致）、mtime 2026-12-14 23:49:21 一致、sha256 `14bb19f29eb147157b56185349e79f5ab88515b1fb30bc0d04deb9aaebd7d74e`；放入 rootfs_unpack（root:root 644），清掉中断残留 partial libxul.so（28,246,016 B）与 `.libxul.so.GNkDHf`（28,049,408 B），删 fxdeb
- **rsync 续传完成**（out/rsync_rootfs2.sh：排除 /usr/lib/firefox/libxul.so，日志 rsync_root2.log）：16:15 启动，16:16 2632M → 16:22 3609M（越过原卡死位置不再卡）→ **16:31:06 attempt1 rc=0 RSYNC_DONE**
  - stats：Number of files 87,843（reg 61,404、dir 7,669、link 18,764、special 6）；Total file size 4,744,512,739 B；本次传输 2,159,216,674 B；全程无卡死
  - 结论加强：卡死与 /usr/lib/firefox/libxul.so 该文件（特定数据）读取相关，而非"累计读取量"
- unpack 校验（out/precheck_unpack.sh）：reg 61,405（含补入 libxul）、dir 7,669、link 18,764；6 个 runtime socket 已删（ibus cache 5 + cups）；/etc/shadow、/etc/netplan、NM system-connections、root/.ssh、home/gauguin/.ssh、root/fxdl 均 absent；/etc/passwd root:root 644、/usr/bin/bash root:root 755；无 /usr/bin/sudo（设备本来没装）；.bash_history 0 B；Downloads 4 个 flac 保留
- 构建（out/build_rootfs_img2.sh，备份 .bak-1635；改：删 socket、img 5500M→6000M、spot check 兼容无 sudo）：
  - 注入 clean shadow（root::、gauguin::，root:shadow 640）、删 .ssh/netplan/NM/histories
  - `truncate 6000M /mnt/f/gauguin-rootfs-20261226.img` + `mkfs.ext4 -q -F -L userdata -U 33a5f299-b335-46c9-8b87-b0f6240f8354 -O 64bit -m 1 -d`（9p 上约 8 分钟）→ `e2fsck -fn` 通过（87837 files, 1221247/1536000 blocks, 0.2% non-contiguous）
  - `xz -T0 -6` → `/mnt/f/gauguin-rootfs-20261226.img.xz`：**1,698,876,188 字节**（1.58 GiB），sha256 `4b7e4c842468b0915f4bf315dbc43db8d7bbd27457ed82709e0651dd8d11afe2`（构建约 6 分钟）
  - 第一次构建因 set -e 遇到设备无 /usr/bin/sudo 的 stat 检查退出（已改脚本）
- 16:44 开始上传 Release snapshot-20261226（id 498109767）：直连 uploads.github.com 实测 ~447KB/s，预计约 60 分钟，后台（curl.exe --data-binary @F:\gauguin-rootfs-20261226.img.xz）
- 文档更新（均先备份 .bak-1647）：REPRODUCE.md（Release 条目 .img.xz+大小/sha256、3.2 xz 刷写+resize2fs、镜像说明：空密码/无 WiFi/sshd PermitEmptyPasswords no/libxul 来源）、README.md Release 条目
- 环境注意：WSL vhdx 在 C:（仅剩 ~12G）；/mnt/f 1.1T；设备 WiFi 访问 packages.mozilla.org 出现网络 I/O 错误（主机走代理才下成）
- 待办：上传完成校验 asset（size=1,698,876,188）；把新脚本/文档/日志同步进 git 镜像并 push；设备无残留待清；回主线（麦克风 TX/摄像头/指纹）并留意扬声器 prepare -22
