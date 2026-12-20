import io, sys, pathlib

ROOT = pathlib.Path('/home/yao14/gauguin/linux-7.3.7')

# ---------- 1) dsi_manager.c: 增加 reset 函数 ----------
p = ROOT / 'drivers/gpu/drm/msm/dsi/dsi_manager.c'
s = p.read_text()

mark = 'msm_dsi_manager_reset_kept_on'
if mark in s:
    print('dsi_manager.c: already patched')
else:
    old = """/* gauguin dsi keep on v1 */
static bool gauguin_dsi_kept_on;
"""
    new = """/* gauguin dsi keep on v1 */
static bool gauguin_dsi_kept_on;

void msm_dsi_manager_reset_kept_on(void)
{
	if (gauguin_dsi_kept_on) {
		pr_info("gauguin dsi keep on v1: reset kept_on for resume\\n");
		gauguin_dsi_kept_on = false;
	}
}
"""
    if old not in s:
        print('dsi_manager.c: pattern NOT FOUND')
        sys.exit(1)
    s = s.replace(old, new, 1)
    p.write_text(s)
    print('dsi_manager.c: patched')

# ---------- 2) dsi.h: 声明 ----------
p2 = ROOT / 'drivers/gpu/drm/msm/dsi/dsi.h'
s2 = p2.read_text()
if mark in s2:
    print('dsi.h: already patched')
else:
    old2 = 'void msm_dsi_manager_tpg_enable(void);\n'
    new2 = 'void msm_dsi_manager_tpg_enable(void);\nvoid msm_dsi_manager_reset_kept_on(void);\n'
    if old2 not in s2:
        print('dsi.h: pattern NOT FOUND')
        sys.exit(1)
    s2 = s2.replace(old2, new2, 1)
    p2.write_text(s2)
    print('dsi.h: patched')

# ---------- 3) msm_kms.c: resume 前 reset ----------
p3 = ROOT / 'drivers/gpu/drm/msm/msm_kms.c'
s3 = p3.read_text()
if mark in s3:
    print('msm_kms.c: already patched')
else:
    old3 = '#include "msm_kms.h"\n'
    new3 = '#include "msm_kms.h"\n#include "dsi/dsi.h"\n'
    if old3 not in s3:
        print('msm_kms.c: include anchor NOT FOUND')
        sys.exit(1)
    s3 = s3.replace(old3, new3, 1)

    old4 = """void msm_kms_pm_complete(struct device *dev)
{
	struct msm_drm_private *priv = dev_get_drvdata(dev);
	struct drm_device *ddev = priv ? priv->dev : NULL;

	if (!priv || !priv->kms)
		return;

	drm_mode_config_helper_resume(ddev);
}"""
    new4 = """void msm_kms_pm_complete(struct device *dev)
{
	struct msm_drm_private *priv = dev_get_drvdata(dev);
	struct drm_device *ddev = priv ? priv->dev : NULL;

	if (!priv || !priv->kms)
		return;

	/*
	 * suspend/resume 会复位 DSI 控制器，kept_on hack 必须清掉，
	 * 否则 resume 的 pre_enable 被跳过，panel DCS 命令超时(-110)、
	 * 屏幕只亮背光不出图。
	 */
	msm_dsi_manager_reset_kept_on();

	drm_mode_config_helper_resume(ddev);
}"""
    if old4 not in s3:
        print('msm_kms.c: pm_complete anchor NOT FOUND')
        sys.exit(1)
    s3 = s3.replace(old4, new4, 1)
    p3.write_text(s3)
    print('msm_kms.c: patched')

print('ALL_OK')
