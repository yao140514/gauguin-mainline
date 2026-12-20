#!/bin/sh
# 查看全部 ipa/modem 相关 dmesg（含错误）
dmesg | grep -iE 'ipa|modem|mpss|q6v5|qrtr|rmnet' | head -60
