// SPDX-License-Identifier: GPL-2.0-only
/*
 * Xiaomi Redmi Note 9 Pro 5G (gauguin) 电池监测驱动
 *
 * 通过 PM7250B ADC (qcom-spmi-adc5) 的 VBAT_SNS 通道读取电池电压，
 * 注册 power_supply 设备，供 upower / phosh 显示电量。
 * 电量由电压查表估算（无库仑计/充电器驱动，充电状态用 USB_IN 电压近似）。
 */
#include <linux/module.h>
#include <linux/of.h>
#include <linux/platform_device.h>
#include <linux/power_supply.h>
#include <linux/iio/consumer.h>
#include <linux/workqueue.h>
#include <linux/delay.h>

#define GAUGUIN_BATT_POLL_MS	30000
/* USB_IN_V_16 通道 processed 值已按 pre-scaling 换算为实际 µV */
#define GAUGUIN_USB_ONLINE_UV	4000000

struct gauguin_battery {
	struct device *dev;
	struct iio_channel *vbat;
	struct iio_channel *usb_in;
	struct power_supply *psy;
	struct delayed_work poll;
	int voltage_uv;
	int capacity;
	bool usb_online;
};

/* 单节锂离子电压 -> 电量估算曲线（µV，升序） */
static const struct {
	int uv;
	int pct;
} gauguin_batt_curve[] = {
	{ 3200000, 0 },
	{ 3350000, 2 },
	{ 3450000, 6 },
	{ 3550000, 14 },
	{ 3650000, 24 },
	{ 3700000, 32 },
	{ 3750000, 40 },
	{ 3800000, 48 },
	{ 3900000, 60 },
	{ 4000000, 70 },
	{ 4100000, 80 },
	{ 4200000, 88 },
	{ 4300000, 95 },
	{ 4400000, 100 },
};

static int gauguin_batt_voltage_to_capacity(int uv)
{
	int i;

	if (uv <= gauguin_batt_curve[0].uv)
		return 0;

	for (i = 1; i < ARRAY_SIZE(gauguin_batt_curve); i++) {
		if (uv <= gauguin_batt_curve[i].uv) {
			int lo = gauguin_batt_curve[i - 1].uv;
			int hi = gauguin_batt_curve[i].uv;
			int pct_lo = gauguin_batt_curve[i - 1].pct;
			int pct_hi = gauguin_batt_curve[i].pct;

			return pct_lo + DIV_ROUND_CLOSEST((uv - lo) * (pct_hi - pct_lo), hi - lo);
		}
	}
	return 100;
}

static int gauguin_batt_get_property(struct power_supply *psy,
				     enum power_supply_property psp,
				     union power_supply_propval *val)
{
	struct gauguin_battery *bat = power_supply_get_drvdata(psy);

	switch (psp) {
	case POWER_SUPPLY_PROP_STATUS:
		val->intval = bat->usb_online ? POWER_SUPPLY_STATUS_CHARGING
					      : POWER_SUPPLY_STATUS_DISCHARGING;
		break;
	case POWER_SUPPLY_PROP_PRESENT:
		val->intval = 1;
		break;
	case POWER_SUPPLY_PROP_TECHNOLOGY:
		val->intval = POWER_SUPPLY_TECHNOLOGY_LION;
		break;
	case POWER_SUPPLY_PROP_VOLTAGE_NOW:
		val->intval = bat->voltage_uv;
		break;
	case POWER_SUPPLY_PROP_CAPACITY:
		val->intval = bat->capacity;
		break;
	default:
		return -EINVAL;
	}
	return 0;
}

static enum power_supply_property gauguin_batt_props[] = {
	POWER_SUPPLY_PROP_STATUS,
	POWER_SUPPLY_PROP_PRESENT,
	POWER_SUPPLY_PROP_TECHNOLOGY,
	POWER_SUPPLY_PROP_VOLTAGE_NOW,
	POWER_SUPPLY_PROP_CAPACITY,
};

static void gauguin_batt_refresh(struct gauguin_battery *bat)
{
	int ret, uv = 0, uusb = 0;

	ret = iio_read_channel_processed(bat->vbat, &uv);
	if (ret < 0)
		dev_warn_ratelimited(bat->dev, "读取 vbat 失败: %d\n", ret);
	else
		bat->voltage_uv = uv;

	if (bat->usb_in) {
		ret = iio_read_channel_processed(bat->usb_in, &uusb);
		if (ret == 0)
			bat->usb_online = uusb > GAUGUIN_USB_ONLINE_UV;
	}

	bat->capacity = gauguin_batt_voltage_to_capacity(bat->voltage_uv);
}

static void gauguin_batt_poll(struct work_struct *work)
{
	struct gauguin_battery *bat = container_of(to_delayed_work(work),
						   struct gauguin_battery, poll);

	gauguin_batt_refresh(bat);
	power_supply_changed(bat->psy);
	schedule_delayed_work(&bat->poll, msecs_to_jiffies(GAUGUIN_BATT_POLL_MS));
}

static const struct power_supply_desc gauguin_batt_desc = {
	.name		= "battery",
	.type		= POWER_SUPPLY_TYPE_BATTERY,
	.properties	= gauguin_batt_props,
	.num_properties	= ARRAY_SIZE(gauguin_batt_props),
	.get_property	= gauguin_batt_get_property,
};

static int gauguin_batt_probe(struct platform_device *pdev)
{
	struct gauguin_battery *bat;
	struct power_supply_config cfg = {};

	bat = devm_kzalloc(&pdev->dev, sizeof(*bat), GFP_KERNEL);
	if (!bat)
		return -ENOMEM;
	bat->dev = &pdev->dev;

	bat->vbat = devm_iio_channel_get(&pdev->dev, "vbat");
	if (IS_ERR(bat->vbat))
		return dev_err_probe(&pdev->dev, PTR_ERR(bat->vbat),
				     "缺少 vbat IIO 通道\n");

	/* USB_IN 通道可选，缺失时仅无法区分充电/放电 */
	bat->usb_in = devm_iio_channel_get(&pdev->dev, "usb-in");
	if (IS_ERR(bat->usb_in)) {
		if (PTR_ERR(bat->usb_in) != -ENODEV)
			return dev_err_probe(&pdev->dev, PTR_ERR(bat->usb_in),
					     "usb-in IIO 通道无效\n");
		bat->usb_in = NULL;
	}

	gauguin_batt_refresh(bat);

	cfg.drv_data = bat;
	bat->psy = devm_power_supply_register(&pdev->dev, &gauguin_batt_desc, &cfg);
	if (IS_ERR(bat->psy))
		return dev_err_probe(&pdev->dev, PTR_ERR(bat->psy),
				     "power_supply 注册失败\n");

	platform_set_drvdata(pdev, bat);
	INIT_DELAYED_WORK(&bat->poll, gauguin_batt_poll);
	schedule_delayed_work(&bat->poll, msecs_to_jiffies(GAUGUIN_BATT_POLL_MS));

	dev_info(&pdev->dev, "battery: %d uV, %d%%\n",
		 bat->voltage_uv, bat->capacity);
	return 0;
}

static void gauguin_batt_remove(struct platform_device *pdev)
{
	struct gauguin_battery *bat = platform_get_drvdata(pdev);

	cancel_delayed_work_sync(&bat->poll);
}

static const struct of_device_id gauguin_batt_of_match[] = {
	{ .compatible = "xiaomi,gauguin-battery" },
	{ }
};
MODULE_DEVICE_TABLE(of, gauguin_batt_of_match);

static struct platform_driver gauguin_batt_driver = {
	.probe	= gauguin_batt_probe,
	.remove	= gauguin_batt_remove,
	.driver	= {
		.name		= "gauguin-battery",
		.of_match_table	= gauguin_batt_of_match,
	},
};
module_platform_driver(gauguin_batt_driver);

MODULE_DESCRIPTION("Xiaomi gauguin (SM7225) 电池监测");
MODULE_LICENSE("GPL");
