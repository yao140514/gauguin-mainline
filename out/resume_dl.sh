#!/bin/bash
cd /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/backup
curl -sS --retry 5 -C - -o userdata_ubuntu_1219c_20261219.img -w 'userdata resume: size=%{size_download} time=%{time_total}s speed=%{speed_download}\n' http://192.168.0.56:8899/userdata.img
echo "curl_rc=$?"
ls -la userdata_ubuntu_1219c_20261219.img
sha256sum userdata_ubuntu_1219c_20261219.img
echo RESUME_DL_DONE
