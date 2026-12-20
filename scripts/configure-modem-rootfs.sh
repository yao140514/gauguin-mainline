#!/bin/bash
# 配置 rootfs：开机依次拉起 adsp 与 modem(mpss)，再重试 WiFi
# 背景：
#   ath10k WCN3990 的 QMI 走 QRTR，IPCRTR 通道由 modem 的 glink 提供；
#   mpss 的 auto_boot=false；adsp auto_boot=true 但固件在 rootfs（probe 时读不到）；
#   modem 的 DOG watchdog 崩溃疑似与 adsp 服务缺失有关，所以先 adsp 后 modem。
# 用法: sudo bash configure-modem-rootfs.sh
set -e
R=/home/yao14/gauguin/ubuntu/root

cat > $R/usr/local/bin/rproc-start <<"EOF"
#!/bin/sh
# 启动一个指定名字的 remoteproc，等它 running；用法: rproc-start <name>
NAME="$1"
RPROC=
for r in /sys/class/remoteproc/remoteproc*; do
    [ -e "$r/state" ] || continue
    case "$(cat "$r/name" 2>/dev/null)" in
        *"$NAME"*) RPROC="$r" ;;
    esac
done

if [ -z "$RPROC" ]; then
    echo "$NAME: 未找到 remoteproc"
    exit 1
fi

st=$(cat "$RPROC/state" 2>/dev/null)
echo "$NAME: $RPROC state=$st"
if [ "$st" = "offline" ]; then
    echo start > "$RPROC/state" 2>/dev/null || echo "$NAME: start 失败"
fi

i=0
while [ $i -lt 60 ]; do
    [ "$(cat "$RPROC/state" 2>/dev/null)" = "running" ] && break
    sleep 1
    i=$((i + 1))
done
echo "$NAME: state=$(cat "$RPROC/state" 2>/dev/null)"
EOF
chmod +x $R/usr/local/bin/rproc-start

cat > $R/usr/local/bin/modem-start <<"EOF"
#!/bin/sh
# adsp → modem → WiFi 重试
/usr/local/bin/rproc-start adsp
/usr/local/bin/rproc-start modem

# 等 glink 的 IPCRTR 通道出现
i=0
while [ $i -lt 20 ]; do
    ls /sys/bus/rpmsg/devices/ 2>/dev/null | grep -q IPCRTR && break
    sleep 1
    i=$((i + 1))
done

if [ -e /sys/bus/platform/drivers/ath10k_snoc/18800000.wifi ] && [ ! -d /sys/class/net/wlan0 ]; then
    echo 18800000.wifi > /sys/bus/platform/drivers/ath10k_snoc/bind 2>/dev/null && echo "wifi: 已触发 ath10k 重试"
fi
exit 0
EOF
chmod +x $R/usr/local/bin/modem-start

cat > $R/etc/systemd/system/modem-start.service <<"EOF"
[Unit]
Description=Start Qualcomm adsp + modem (mpss) and retry WCN3990 WiFi
After=local-fs.target
Before=network-pre.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/modem-start
TimeoutStartSec=180
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF

mkdir -p $R/etc/systemd/system/multi-user.target.wants
ln -sf ../modem-start.service $R/etc/systemd/system/multi-user.target.wants/modem-start.service

echo "OK: modem-start 已更新（adsp → modem → WiFi）"
