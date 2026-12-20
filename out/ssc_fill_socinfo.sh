#!/bin/bash
ssh -o ConnectTimeout=10 -o BatchMode=yes root@192.168.0.56 '
BASE=/usr/share/qcom/sm7225/Xiaomi/gauguin
echo "=== cmdline ==="
cat /proc/cmdline | head -c 600; echo
echo "=== 写入 socinfo 缺失文件 ==="
printf "MTP" > $BASE/socinfo/hw_platform
printf "0x00000000" > $BASE/socinfo/platform_subtype
printf "0" > $BASE/socinfo/platform_subtype_id
printf "0x00000000" > $BASE/socinfo/platform_version
chmod 644 $BASE/socinfo/*
ls -la $BASE/socinfo
for f in hw_platform platform_subtype platform_subtype_id platform_version soc_id revision; do echo -n "$f = "; cat $BASE/socinfo/$f; echo; done
echo "=== 重启服务 ==="
systemctl restart hexagonrpcd-adsp-rootpd.service
sleep 1
systemctl restart hexagonrpcd-adsp-sensorspd.service
sleep 8
echo "=== 状态 ==="
systemctl is-active hexagonrpcd-adsp-rootpd hexagonrpcd-adsp-sensorspd
echo "=== sensorspd 最近日志 ==="
journalctl -u hexagonrpcd-adsp-sensorspd --since "-1min" --no-pager | tail -25
echo "=== rootpd 最近日志 ==="
journalctl -u hexagonrpcd-adsp-rootpd --since "-1min" --no-pager | tail -10
echo "=== 等待 55s 看是否还崩 ==="
sleep 55
echo "dmesg 最近 sensor/crash:"
dmesg | grep -E "sensor_process|qsh_process|fastrpc" | tail -6
echo "crash 总数: $(dmesg | grep -cE "sensor_process.*crash")"
echo "=== 当前时间/uptime ==="; date +%T; uptime
echo SSC_FILL_SOCINFO_DONE
'
echo RC=$?
