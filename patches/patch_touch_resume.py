#!/usr/bin/env python3
"""触摸驱动：显示关闭/打开后尽快恢复 NT36672C 扫描（幂等，v3）

背景：该触摸 MCU 只有在"显示正在运行"时上传固件才会开始扫描（vendor
驱动在 resume 路径里重传）。v1/v2 是显示打开后固定等 1s/2s 再重传固件，
总恢复时间 2.5s 以上。

v3 改为两段式：
  1. 显示打开后仅等 300ms 就先做"快路径探测"：连续读两次 point report，
     只要数据在变就说明控制器仍在扫描，直接恢复，不重传固件
  2. 只有探测失败才重传固件（与 v2 相同），失败后每 2s 再探测

配合面板驱动保持 vddio 常开（patch_panel_keep_vddio.py），唤醒时触摸
控制器多数情况下并未掉电，快路径能把恢复时间压到 ~400ms。

用法:
    python3 patch_touch_resume.py <novatek-nt36672c-spi.c>
"""
import pathlib
import sys

MARK = "gauguin touch resume v3"

path = pathlib.Path(sys.argv[1] if len(sys.argv) > 1
                    else "drivers/input/touchscreen/novatek-nt36672c-spi.c")
src = path.read_text()

if MARK in src:
    print("touch resume already applied")
    sys.exit(0)
if "gauguin touch resume" in src:
    sys.exit("!! 检测到旧版 touch resume 补丁，请从干净源重新构建")

# 1) 全局指针与显示状态
old = "\tstruct delayed_work poll_work;\n};\n"
new = ("\tstruct delayed_work poll_work;\n};\n\n"
       "/* " + MARK + " */\n"
       "static struct nvt_ts *nvt_ts_global;\n"
       "static bool nvt_display_on = true;\n")
if old not in src:
    sys.exit("!! 找不到 nvt_ts 结构体尾部")
src = src.replace(old, new, 1)

# 2) 导出显示事件函数（面板驱动在 DPMS 切换时调用）
old = "static void nvt_poll_work(struct work_struct *work)"
new = ("/* " + MARK + ": panel driver calls this on DPMS transitions */\n"
       "void novatek_nt36672c_display_event(bool on)\n"
       "{\n"
       "\tstruct nvt_ts *ts = nvt_ts_global;\n\n"
       "\tnvt_display_on = on;\n"
       "\tif (!ts)\n"
       "\t\treturn;\n\n"
       "\tts->scanning = false;\n"
       "\tts->retries = 0;\n"
       "\t/* 300 ms for the DSI stream to settle, then probe */\n"
       "\tts->next_retry = on ? ts->poll_ticks + 15 : 0;\n"
       "}\n"
       "EXPORT_SYMBOL_GPL(novatek_nt36672c_display_event);\n\n"
       "static void nvt_poll_work(struct work_struct *work)")
if old not in src:
    sys.exit("!! 找不到 nvt_poll_work 定义")
src = src.replace(old, new, 1)

# 3) 重试块整体替换为"快路径探测 + 必要时重传"
old = """	if (!ts->scanning && ts->retries < 8 &&
	    ts->poll_ticks >= ts->next_retry) {
		u8 a[NVT_POINT_DATA_LEN + 1] = { 0 };
		u8 b[NVT_POINT_DATA_LEN + 1] = { 0 };
		u8 state = 0;
		int ret;

		ts->retries++;
		ts->next_retry = ts->poll_ticks + 200;	/* 4 s */

		mutex_lock(&ts->lock);
		nvt_hw_reset(ts);
		ret = nvt_download_firmware(ts);
		if (!ret)
			ret = nvt_check_reset_state(ts, NVT_STATE_NORMAL_RUN,
						    &state);
		mutex_unlock(&ts->lock);

		if (!ret) {
			nvt_read_report(ts, a);
			msleep(120);
			nvt_read_report(ts, b);
			if (memcmp(a, b, sizeof(a)))
				ts->scanning = true;
		}

		dev_info(&ts->spi->dev,
			 "bring-up retry %u: state=0x%02x ret=%d scanning=%d\\n",
			 ts->retries, state, ret, ts->scanning);
	}
"""
new = """	if (nvt_display_on && !ts->scanning &&
	    ts->poll_ticks >= ts->next_retry) {
		u8 a[NVT_POINT_DATA_LEN + 1] = { 0 };
		u8 b[NVT_POINT_DATA_LEN + 1] = { 0 };

		/*
		 * """ + MARK + """: fast path.  vddio is kept alive across
		 * DPMS off, so the controller usually keeps scanning.  Just
		 * watch the report buffer for ~100 ms before spending time
		 * re-uploading the firmware.
		 */
		nvt_read_report(ts, a);
		msleep(40);
		nvt_read_report(ts, b);
		if (!memcmp(a, b, sizeof(a))) {
			u8 c[NVT_POINT_DATA_LEN + 1] = { 0 };

			msleep(40);
			nvt_read_report(ts, c);
			if (memcmp(b, c, sizeof(b)))
				ts->scanning = true;
		} else {
			ts->scanning = true;
		}

		if (ts->scanning)
			dev_info(&ts->spi->dev,
				 "resume fast path: controller still scanning\\n");

		if (!ts->scanning && ts->retries < 8) {
			u8 state = 0;
			int ret;

			ts->retries++;
			ts->next_retry = ts->poll_ticks + 100;	/* 2 s */

			mutex_lock(&ts->lock);
			nvt_hw_reset(ts);
			ret = nvt_download_firmware(ts);
			if (!ret)
				ret = nvt_check_reset_state(ts,
					NVT_STATE_NORMAL_RUN, &state);
			mutex_unlock(&ts->lock);

			if (!ret) {
				nvt_read_report(ts, a);
				msleep(120);
				nvt_read_report(ts, b);
				if (memcmp(a, b, sizeof(a)))
					ts->scanning = true;
			}

			dev_info(&ts->spi->dev,
				 "bring-up retry %u: state=0x%02x ret=%d scanning=%d\\n",
				 ts->retries, state, ret, ts->scanning);
		} else if (!ts->scanning) {
			/* give up re-flashing, keep probing occasionally */
			ts->next_retry = ts->poll_ticks + 500;
		}
	}
"""
if old not in src:
    sys.exit("!! 找不到原始重试代码块")
src = src.replace(old, new, 1)

# 4) probe 记录实例
old = '\tdev_info(&spi->dev, "touch ready: 10 fingers, %dx%d\\n",'
new = ("\tnvt_ts_global = ts;\n"
       '\tdev_info(&spi->dev, "touch ready: 10 fingers, %dx%d\\n",')
if old not in src:
    sys.exit("!! 找不到 probe 尾部")
src = src.replace(old, new, 1)

path.write_text(src)
print("touch resume v3 patch applied")
