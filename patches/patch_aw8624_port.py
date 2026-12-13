#!/usr/bin/env python3
"""把 vendor AW8624 触觉驱动移植进 mainline 内核（幂等，v2）

来源：LineageOS/android_kernel_xiaomi_surya drivers/misc/aw8624_haptic
（gauguin 下游在 i2c10@0x5a 使用同一颗芯片，DTS 参数来自
 gauguin-sm6350.dtsi: aw8624_haptic@5A）

用法:
    python3 patch_aw8624_port.py <kernel_root>

v2 适配点（7.3.x）:
  1. asm/uaccess.h -> linux/uaccess.h
  2. of_gpio.h 已删除: 改用 devm_gpiod_get_optional() + gpiod_* API
     （7.3 不再提供 of_get_named_gpio / legacy 整数 GPIO 申请）
  3. pm_qos_* -> cpu_latency_qos_*
  4. request_firmware_nowait 第二参数 FW_ACTION_HOTPLUG -> true
  5. i2c probe 去掉 id 参数, remove 返回 void
  6. 禁用 ENABLE_PIN_CONTROL（走 gpiod 路径，不依赖 pinctrl 状态）
  7. Kconfig / Makefile 注册 CONFIG_INPUT_AW8624

每次运行都用源目录的原始文件重新生成（确定性），源文件即备份。
"""
import pathlib
import re
import shutil
import sys

MARK = "gauguin aw8624 port v2"

kroot = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".")
srcdir = pathlib.Path(__file__).resolve().parent / "aw8624"
dst = kroot / "drivers/input/misc"

if not srcdir.is_dir():
    sys.exit("!! 找不到源目录 %s" % srcdir)

# ---------- 1. 复制原始文件 ----------
for name in ("aw8624.c", "aw8624.h", "aw8624_reg.h"):
    s = srcdir / name
    if not s.exists():
        sys.exit("!! 缺少源文件 %s" % s)
    shutil.copyfile(s, dst / name)
print("源文件已复制到 %s" % dst)

# ---------- 2. aw8624.c API 适配 ----------
cpath = dst / "aw8624.c"
src = cpath.read_text()


def sub(old, new, required=True):
    global src
    if old in src:
        src = src.replace(old, new)
    elif required:
        sys.exit("!! aw8624.c 找不到片段: %s" % old.splitlines()[0][:70])


# 头文件
sub("#include <asm/uaccess.h>", "#include <linux/uaccess.h>")
sub("#include <linux/of_gpio.h>", "#include <linux/gpio/consumer.h>")
sub("#include <linux/delay.h>",
    "#include <linux/delay.h>\n"
    "#include <linux/hrtimer.h>\n"
    "#include <linux/vmalloc.h>\n"
    "#include <linux/timekeeping.h>")

# do_gettimeofday 已删除 -> ktime_get_real_ts64 + timespec64
src = src.replace("do_gettimeofday(&aw8624->start);",
                  "ktime_get_real_ts64(&aw8624->start);")
src = src.replace("do_gettimeofday(&aw8624->end);",
                  "ktime_get_real_ts64(&aw8624->end);")
src = src.replace("(aw8624->end.tv_usec - aw8624->start.tv_usec)",
                  "(aw8624->end.tv_nsec - aw8624->start.tv_nsec) / 1000")

# hrtimer_init 已删除 -> hrtimer_setup(timer, function, clock, mode)
sub("\thrtimer_init(&aw8624->haptic_audio.timer, CLOCK_MONOTONIC,\n"
    "\t\t     HRTIMER_MODE_REL);\n"
    "\taw8624->haptic_audio.timer.function = aw8624_haptic_audio_timer_func;\n",
    "\thrtimer_setup(&aw8624->haptic_audio.timer,\n"
    "\t\t      aw8624_haptic_audio_timer_func, CLOCK_MONOTONIC,\n"
    "\t\t      HRTIMER_MODE_REL);\n")
sub("\thrtimer_init(&aw8624->timer, CLOCK_MONOTONIC, HRTIMER_MODE_REL);\n"
    "\taw8624->timer.function = aw8624_vibrator_timer_func;\n",
    "\thrtimer_setup(&aw8624->timer, aw8624_vibrator_timer_func,\n"
    "\t\t      CLOCK_MONOTONIC, HRTIMER_MODE_REL);\n")
sub("\thrtimer_init(&aw8624->stop_timer, CLOCK_MONOTONIC, "
    "HRTIMER_MODE_REL);\n"
    "\taw8624->stop_timer.function = qti_hap_stop_timer;\n"
    "\thrtimer_init(&aw8624->hap_disable_timer, CLOCK_MONOTONIC,\n"
    "\t\t     HRTIMER_MODE_REL);\n"
    "\taw8624->hap_disable_timer.function = qti_hap_disable_timer;\n",
    "\thrtimer_setup(&aw8624->stop_timer, qti_hap_stop_timer,\n"
    "\t\t      CLOCK_MONOTONIC, HRTIMER_MODE_REL);\n"
    "\thrtimer_setup(&aw8624->hap_disable_timer, qti_hap_disable_timer,\n"
    "\t\t      CLOCK_MONOTONIC, HRTIMER_MODE_REL);\n")

# pm_qos -> cpu_latency_qos
src, n = re.subn(
    r"pm_qos_add_request\(&pm_qos_req_vb, PM_QOS_CPU_DMA_LATENCY,\s*"
    r"PM_QOS_VALUE_VB\);",
    "cpu_latency_qos_add_request(&pm_qos_req_vb, PM_QOS_VALUE_VB);",
    src)
if n < 2:
    sys.exit("!! cpu_latency_qos 替换数量异常: %d" % n)
src, n = re.subn(r"pm_qos_remove_request\(&pm_qos_req_vb\);",
                 "cpu_latency_qos_remove_request(&pm_qos_req_vb);", src)
if n < 2:
    sys.exit("!! cpu_latency_qos remove 替换数量异常: %d" % n)

# 固件异步加载（第二参数改为 bool uevent）
sub("request_firmware_nowait(THIS_MODULE, FW_ACTION_HOTPLUG,",
    "request_firmware_nowait(THIS_MODULE, true,")

# i2c probe/remove 新签名
sub("aw8624_i2c_probe(struct i2c_client *i2c, const struct i2c_device_id *id)",
    "aw8624_i2c_probe(struct i2c_client *i2c)")
sub("static int aw8624_i2c_remove(struct i2c_client *i2c)",
    "static void aw8624_i2c_remove(struct i2c_client *i2c)")
sub("\tdevm_kfree(&i2c->dev, aw8624);\n\taw8624 = NULL;\n\n\treturn 0;\n}",
    "\tdevm_kfree(&i2c->dev, aw8624);\n\taw8624 = NULL;\n}")

# ---------- 3. GPIO: 整数 legacy -> gpiod ----------
# parse_dt 获取 GPIO
sub(
    '\taw8624->reset_gpio = of_get_named_gpio(np, "reset-gpio", 0);\n'
    "\tif (aw8624->reset_gpio < 0) {\n"
    "\t\tdev_err(dev,\n"
    '\t\t\t"%s: no reset gpio provided, will not HW reset device\\n",\n'
    "\t\t\t__func__);\n"
    "\t\treturn -EINVAL;\n"
    "\t} else {\n"
    '\t\tdev_info(dev, "%s: reset gpio provided ok\\n", __func__);\n'
    "\t}\n"
    '\taw8624->irq_gpio = of_get_named_gpio(np, "irq-gpio", 0);\n'
    "\tif (aw8624->irq_gpio < 0) {\n"
    '\t\tdev_err(dev, "%s: no irq gpio provided.\\n", __func__);\n'
    "\t} else {\n"
    '\t\tdev_info(dev, "%s: irq gpio provided ok.\\n", __func__);\n'
    "\t}",
    '\taw8624->reset_gpio = devm_gpiod_get_optional(dev, "reset",\n'
    "\t\t\t\t\t\tGPIOD_OUT_LOW);\n"
    "\tif (IS_ERR(aw8624->reset_gpio))\n"
    "\t\treturn PTR_ERR(aw8624->reset_gpio);\n"
    "\tif (!aw8624->reset_gpio) {\n"
    "\t\tdev_err(dev,\n"
    '\t\t\t"%s: no reset gpio provided, will not HW reset device\\n",\n'
    "\t\t\t__func__);\n"
    "\t\treturn -EINVAL;\n"
    "\t} else {\n"
    '\t\tdev_info(dev, "%s: reset gpio provided ok\\n", __func__);\n'
    "\t}\n"
    '\taw8624->irq_gpio = devm_gpiod_get_optional(dev, "irq", GPIOD_IN);\n'
    "\tif (IS_ERR(aw8624->irq_gpio))\n"
    "\t\treturn PTR_ERR(aw8624->irq_gpio);\n"
    "\tif (!aw8624->irq_gpio) {\n"
    '\t\tdev_err(dev, "%s: no irq gpio provided.\\n", __func__);\n'
    "\t} else {\n"
    '\t\tdev_info(dev, "%s: irq gpio provided ok.\\n", __func__);\n'
    "\t}")

# 无 DTS 分支的初值
sub("\t\taw8624->reset_gpio = -1;\n\t\taw8624->irq_gpio = -1;",
    "\t\taw8624->reset_gpio = NULL;\n\t\taw8624->irq_gpio = NULL;")

# 删除 legacy GPIO 申请块（devm_gpiod_get 已申请）
sub(
    "\tif (!aw8624->enable_pin_control) {\n"
    "\t\tif (gpio_is_valid(aw8624->reset_gpio)) {\n"
    "\t\t\tret =\n"
    "\t\t\t    devm_gpio_request_one(&i2c->dev, aw8624->reset_gpio,\n"
    "\t\t\t\t\t\t  GPIOF_OUT_INIT_LOW,\n"
    '\t\t\t\t\t\t  "aw8624_rst");\n'
    "\t\t\tif (ret) {\n"
    '\t\t\t\tdev_err(&i2c->dev, "%s: rst request failed\\n",\n'
    "\t\t\t\t\t__func__);\n"
    "\t\t\t\tgoto err_reset_gpio_request;\n"
    "\t\t\t}\n"
    "\t\t}\n"
    "\t}\n"
    "\n"
    "\tif (gpio_is_valid(aw8624->irq_gpio)) {\n"
    "\t\tret = devm_gpio_request_one(&i2c->dev, aw8624->irq_gpio,\n"
    '\t\t\t\t\t    GPIOF_DIR_IN, "aw8624_int");\n'
    "\t\tif (ret) {\n"
    '\t\t\tdev_err(&i2c->dev, "%s: int request failed\\n",\n'
    "\t\t\t\t__func__);\n"
    "\t\t\tgoto err_irq_gpio_request;\n"
    "\t\t}\n"
    "\t}\n"
    "\n",
    "\t/* %s: GPIO 已由 devm_gpiod_get_optional() 申请 */\n\n" % MARK)

# GPIO 有效性判断 + 中断号
sub("if (gpio_is_valid(aw8624->irq_gpio) &&", "if (aw8624->irq_gpio &&")
src = src.replace("gpio_to_irq(aw8624->irq_gpio)",
                  "gpiod_to_irq(aw8624->irq_gpio)")
sub("if (aw8624 && gpio_is_valid(aw8624->reset_gpio)) {",
    "if (aw8624 && aw8624->reset_gpio) {")
sub("gpio_set_value_cansleep(aw8624->reset_gpio, 0);",
    "gpiod_set_value_cansleep(aw8624->reset_gpio, 0);")
sub("gpio_set_value_cansleep(aw8624->reset_gpio, 1);",
    "gpiod_set_value_cansleep(aw8624->reset_gpio, 1);")

# 错误路径 / remove 中的释放（devm gpiod 自动释放）
sub(
    "err_sysfs:\n"
    "\tdevm_free_irq(&i2c->dev, gpiod_to_irq(aw8624->irq_gpio), aw8624);\n"
    "destroy_ff:\n"
    "\tinput_ff_destroy(aw8624->input_dev);\n"
    "err_irq:\n"
    "err_id:\n"
    "\tif (gpio_is_valid(aw8624->irq_gpio))\n"
    "\t\tdevm_gpio_free(&i2c->dev, aw8624->irq_gpio);\n"
    "err_irq_gpio_request:\n"
    "\tif (gpio_is_valid(aw8624->reset_gpio))\n"
    "\t\tdevm_gpio_free(&i2c->dev, aw8624->reset_gpio);\n"
    "err_reset_gpio_request:\n"
    "err_parse_dt:\n",
    "err_sysfs:\n"
    "\tif (aw8624->irq_gpio)\n"
    "\t\tdevm_free_irq(&i2c->dev, gpiod_to_irq(aw8624->irq_gpio),\n"
    "\t\t\t      aw8624);\n"
    "destroy_ff:\n"
    "\tinput_ff_destroy(aw8624->input_dev);\n"
    "err_irq:\n"
    "err_id:\n"
    "err_parse_dt:\n")

sub(
    "\tdevm_free_irq(&i2c->dev, gpiod_to_irq(aw8624->irq_gpio), aw8624);\n"
    "\n"
    "\tif (gpio_is_valid(aw8624->irq_gpio))\n"
    "\t\tdevm_gpio_free(&i2c->dev, aw8624->irq_gpio);\n"
    "\tif (gpio_is_valid(aw8624->reset_gpio))\n"
    "\t\tdevm_gpio_free(&i2c->dev, aw8624->reset_gpio);\n",
    "\tif (aw8624->irq_gpio)\n"
    "\t\tdevm_free_irq(&i2c->dev, gpiod_to_irq(aw8624->irq_gpio),\n"
    "\t\t\t      aw8624);\n")

src = "/* %s */\n" % MARK + src
cpath.write_text(src)
print("aw8624.c: 移植改造完成")

# ---------- 4. aw8624.h ----------
hpath = dst / "aw8624.h"
hsrc = hpath.read_text()
old = "#define ENABLE_PIN_CONTROL\n"
if old not in hsrc:
    sys.exit("!! aw8624.h 找不到 ENABLE_PIN_CONTROL")
hsrc = hsrc.replace(
    old,
    "/* %s: 走 gpiod 路径，不依赖 pinctrl 状态 */\n"
    "/* #define ENABLE_PIN_CONTROL */\n" % MARK, 1)
if "\tint reset_gpio;\n\tint irq_gpio;" not in hsrc:
    sys.exit("!! aw8624.h 找不到 gpio 成员")
hsrc = hsrc.replace("\tint reset_gpio;\n\tint irq_gpio;",
                    "\tstruct gpio_desc *reset_gpio;\n"
                    "\tstruct gpio_desc *irq_gpio;", 1)
if "struct timeval start, end;" in hsrc:
    hsrc = hsrc.replace("struct timeval start, end;",
                        "struct timespec64 start, end;", 1)
if "struct gpio_desc;" not in hsrc:
    hsrc = hsrc.replace("struct aw8624 {",
                        "struct gpio_desc;\n\nstruct aw8624 {", 1)
# VIB_DEBUG 空宏会让 `if (x) VIB_DEBUG(...);` 触发 -Wempty-body
old = "#define VIB_DEBUG(fmt, args...)\n"
if old in hsrc:
    hsrc = hsrc.replace(old,
                        "#define VIB_DEBUG(fmt, args...) do { } while (0)\n", 1)
hpath.write_text(hsrc)
print("aw8624.h: 头文件改造完成")

# ---------- 5. Kconfig / Makefile ----------
kconf = kroot / "drivers/input/misc/Kconfig"
mk = kroot / "drivers/input/misc/Makefile"

ktext = kconf.read_text()
if "config INPUT_AW8624" not in ktext:
    shutil.copyfile(kconf, str(kconf) + ".bak-aw8624")
    anchor = "config INPUT_AW86927\n"
    entry = (
        "config INPUT_AW8624\n"
        "\ttristate \"Awinic AW8624 Haptic Driver Support\"\n"
        "\tdepends on I2C && INPUT\n"
        "\thelp\n"
        "\t  Say Y here if you have an Awinic AW8624 haptic chip.\n"
        "\n"
        "\t  To compile this driver as a module, choose M here: the\n"
        "\t  module will be called aw8624.\n"
        "\n")
    if anchor not in ktext:
        sys.exit("!! Kconfig 找不到 INPUT_AW86927 锚点")
    ktext = ktext.replace(anchor, entry + anchor, 1)
    kconf.write_text(ktext)
    print("Kconfig: INPUT_AW8624 已添加")
else:
    print("Kconfig: 已注册")

mtext = mk.read_text()
if "CONFIG_INPUT_AW8624" not in mtext:
    shutil.copyfile(mk, str(mk) + ".bak-aw8624")
    anchor = "obj-$(CONFIG_INPUT_AW86927)\t\t+= aw86927.o\n"
    if anchor not in mtext:
        sys.exit("!! Makefile 找不到 INPUT_AW86927 锚点")
    mtext = mtext.replace(
        anchor,
        "obj-$(CONFIG_INPUT_AW8624)\t\t+= aw8624.o\n" + anchor, 1)
    mk.write_text(mtext)
    print("Makefile: aw8624.o 已添加")
else:
    print("Makefile: 已注册")

print("AW8624 移植补丁完成")
