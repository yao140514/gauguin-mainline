#!/bin/bash
set -e
R=/home/yao14/gauguin/ubuntu/root
BASE=$R/usr/share/qcom/sm7225/Xiaomi/gauguin

echo "== hexagonrpcd =="
sudo install -D -m 755 /tmp/hexagonrpcd-arm64 $R/usr/local/bin/hexagonrpcd

echo "== sensors data =="
sudo mkdir -p $BASE/sensors/config $BASE/sensors/registry $BASE/acdb $BASE/dsp/adsp $BASE/socinfo
sudo cp -a /home/yao14/gauguin/tmp/vendor-extract/etc/sensors/config/. $BASE/sensors/config/
sudo cp /home/yao14/gauguin/tmp/vendor-extract/etc/sensors/sns_reg_config $BASE/sensors/sns_reg.conf
sudo cp /home/yao14/gauguin/tmp/vendor-extract/etc/sensors/hals.conf $BASE/sensors/ 2>/dev/null || true
sudo cp /home/yao14/gauguin/tmp/vendor-extract/etc/sensors/judge_calibrated.json $BASE/sensors/ 2>/dev/null || true
sudo tar xzf /tmp/registry.tar.gz -C $BASE/sensors/registry
sudo cp -a /home/yao14/gauguin/tmp/vendor-extract/acdb/acdbdata/. $BASE/acdb/

echo "== socinfo =="
printf "Snapdragon\n" | sudo tee $BASE/socinfo/family >/dev/null
printf "SM7225\n" | sudo tee $BASE/socinfo/machine >/dev/null
printf "1.0\n" | sudo tee $BASE/socinfo/revision >/dev/null
printf "3944683096\n" | sudo tee $BASE/socinfo/serial_number >/dev/null
printf "459\n" | sudo tee $BASE/socinfo/soc_id >/dev/null
printf "MTP\n" | sudo tee $BASE/socinfo/hw_platform >/dev/null
printf "0x00000000\n" | sudo tee $BASE/socinfo/platform_subtype >/dev/null
printf "0" | sudo tee $BASE/socinfo/platform_subtype_id >/dev/null
printf "0x00000000\n" | sudo tee $BASE/socinfo/platform_version >/dev/null
sudo chmod -R a+rX $BASE

echo "== udev rules =="
sudo mkdir -p $R/etc/udev/rules.d
printf 'SUBSYSTEM=="misc", KERNEL=="fastrpc-*", OWNER="fastrpc", GROUP="fastrpc", MODE="600"\n' | sudo tee $R/etc/udev/rules.d/10-fastrpc.rules >/dev/null
printf 'SUBSYSTEM=="misc", KERNEL=="fastrpc-adsp*", ENV{ACCEL_MOUNT_MATRIX}="-1, 0, 0; 0, -1, 0; 0, 0, 1"\n' | sudo tee $R/etc/udev/rules.d/99-gauguin-sensors.rules >/dev/null

echo "== systemd units =="
sudo tee $R/etc/systemd/system/hexagonrpcd-adsp-rootpd.service >/dev/null <<'EOF'
[Unit]
Description=Server for FastRPC remote procedure calls from Qualcomm ADSP - RootPD
Conflicts=suspend.target
Before=suspend.target
ConditionPathExists=!/dev/fastrpc-sdsp

[Service]
ExecStart=/usr/local/bin/hexagonrpcd -f /dev/fastrpc-adsp -d adsp
Restart=always
RestartSec=3
User=fastrpc
Group=fastrpc

[Install]
WantedBy=multi-user.target
EOF

sudo tee $R/etc/systemd/system/hexagonrpcd-adsp-sensorspd.service >/dev/null <<'EOF'
[Unit]
Description=Server for FastRPC remote procedure calls from Qualcomm ADSP - sensorspd
Conflicts=suspend.target
Before=suspend.target
After=hexagonrpcd-adsp-rootpd.service
ConditionPathExists=!/dev/fastrpc-sdsp

[Service]
ExecStart=/usr/local/bin/hexagonrpcd -f /dev/fastrpc-adsp -d adsp -s -O /var/lib/hexagonrpcd/overlay
Restart=always
RestartSec=3
User=fastrpc
Group=fastrpc

[Install]
WantedBy=multi-user.target
EOF

sudo mkdir -p $R/etc/systemd/system/multi-user.target.wants
sudo ln -sf /etc/systemd/system/hexagonrpcd-adsp-rootpd.service $R/etc/systemd/system/multi-user.target.wants/hexagonrpcd-adsp-rootpd.service
sudo ln -sf /etc/systemd/system/hexagonrpcd-adsp-sensorspd.service $R/etc/systemd/system/multi-user.target.wants/hexagonrpcd-adsp-sensorspd.service

echo "== fastrpc user/group =="
sudo mkdir -p $R/proc $R/sys $R/dev
mountpoint -q $R/dev || sudo mount --bind /dev $R/dev
sudo chroot $R /bin/bash -c 'getent group fastrpc >/dev/null || groupadd -r fastrpc; id fastrpc >/dev/null 2>&1 || useradd -r -g fastrpc -d /var/lib/fastrpc -s /usr/sbin/nologin fastrpc; id fastrpc'
sudo umount $R/dev 2>/dev/null || true

sudo mkdir -p $R/var/lib/fastrpc $R/var/lib/hexagonrpcd/overlay
FUID=$(grep '^fastrpc:' $R/etc/passwd | cut -d: -f3)
FGID=$(grep '^fastrpc:' $R/etc/passwd | cut -d: -f4)
sudo chown $FUID:$FGID $R/var/lib/fastrpc $R/var/lib/hexagonrpcd/overlay
echo "fastrpc uid=$FUID gid=$FGID"
echo "== verify =="
ls -la $R/usr/local/bin/hexagonrpcd
sudo ls $BASE
echo "config=$(sudo ls $BASE/sensors/config | wc -l) registry=$(sudo ls $BASE/sensors/registry | wc -l)"
sudo cat $BASE/socinfo/soc_id $BASE/socinfo/hw_platform
echo DEPLOY_SSC_DONE
