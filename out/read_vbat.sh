#!/bin/sh
# 读 PM7250B vbat_sns 电压（只读）
D=/sys/bus/iio/devices/iio:device1
echo "name=$(cat $D/name)"
echo "vbat_sns_input=$(cat $D/in_voltage_vbat_sns_input 2>/dev/null)"
echo "vbat_sns_raw? $(ls $D | grep vbat)"
echo "--- all files ---"
ls $D
