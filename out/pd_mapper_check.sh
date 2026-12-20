#!/bin/bash
# 检查设备上是否有 pd-mapper 及相关资源
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 '
echo "=== 1) pd-mapper 可执行 ==="
which pd-mapper 2>&1; ls -la /usr/bin/pd-mapper /usr/sbin/pd-mapper /usr/libexec/pd-mapper 2>/dev/null
echo "=== 2) 相关 systemd unit ==="
systemctl list-unit-files 2>/dev/null | grep -iE "pd-mapper|qcom|rmtfs|qrtr|modem|qmi" | head -20
echo "=== 3) /lib/firmware/qcom 下 pd 目录 ==="
ls -la /lib/firmware/qcom/ | grep -iE "pd|modem|ipa|adsp" | tail -30
ls -la /lib/firmware/qcom/pd 2>/dev/null | head -20
echo "=== 4) /usr/share/qcom 或类似 ==="
ls -la /usr/share/qcom 2>/dev/null | head -20
find / -maxdepth 4 -iname "*pd-mapper*" -o -iname "*.pd.json" 2>/dev/null | head -10
echo "=== 5) 相关进程 ==="
ps aux | grep -iE "pd-mapper|rmtfs|qmi|qrtr|modem" | grep -v grep
echo "=== 6) apt 缓存里是否有 pd-mapper ==="
apt-cache policy pd-mapper 2>/dev/null | head -5; dpkg -l 2>/dev/null | grep -iE "pd-mapper|rmtfs|libqmi|modemmanager" | head -10
echo PD_DONE
' 2>&1
echo "SCRIPT_RC=$?"
