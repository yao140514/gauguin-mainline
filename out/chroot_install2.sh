#!/bin/bash
set -e
bash /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out/binfmt_reg.sh || true
R=/home/yao14/gauguin/ubuntu/root
for d in proc sys dev dev/pts; do
    [ -d $R/$d ] || sudo mkdir -p $R/$d
    mountpoint -q $R/$d || sudo mount --bind /$d $R/$d
done
sudo cp /etc/resolv.conf $R/etc/resolv.conf
PKGS="phosh phoc phosh-osk-stub gnome-settings-daemon gnome-control-center seatd kbd libcap2-bin pipewire wireplumber pipewire-pulse network-manager systemd-timesyncd meson ninja-build pkg-config libglib2.0-dev libqmi-glib-dev libprotobuf-c-dev protobuf-c-compiler libgudev-1.0-dev libpolkit-gobject-1-dev libudev-dev gobject-introspection libgirepository1.0-dev python3-dev libmbim-glib-dev protobuf-compiler python3-pip iio-sensor-proxy"
sudo chroot $R /bin/bash -c "export DEBIAN_FRONTEND=noninteractive; apt-get update > /tmp/apt2.log 2>&1; apt-get install -y $PKGS >> /tmp/apt2.log 2>&1; echo INSTALL2_RC=\$? >> /tmp/apt2.log; tail -3 /tmp/apt2.log"
echo CHROOT_INSTALL2_DONE
