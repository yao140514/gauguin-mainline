#!/bin/bash
cd /mnt/c/Users/yao14/Documents/Trae-CN/temp_20261204_01/out
sed -i 's/\r$//' sms_test_device.sh
scp -o ConnectTimeout=8 sms_test_device.sh root@192.168.0.56:/root/sms_test_device.sh
ssh -o ConnectTimeout=8 -o BatchMode=yes root@192.168.0.56 'sh /root/sms_test_device.sh'
