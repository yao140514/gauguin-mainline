#!/bin/bash
# 从设备（重启窗口内）抓取 persist registry 与 socinfo 内容
H="-o ConnectTimeout=5 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.56"
rm -f /tmp/registry.tar.gz /tmp/socinfo.txt
ok=0
for i in $(seq 1 25); do
    if ssh $H 'echo READY' >/dev/null 2>&1; then
        echo "SSH_CONNECTED try=$i"
        ssh $H 'mkdir -p /mnt/probe23; mountpoint -q /mnt/probe23 || mount -o ro /dev/sda23 /mnt/probe23; if [ -d /mnt/probe23/sensors/registry/registry ]; then tar czf /tmp/registry.tar.gz -C /mnt/probe23/sensors/registry/registry . ; echo TAR_OK; else echo NO_REG_DIR; ls /mnt/probe23 | head; fi; umount /mnt/probe23 2>/dev/null; ls -la /tmp/registry.tar.gz 2>/dev/null; for f in /sys/devices/soc0/*; do echo "SOCFILE:$f=$(cat $f 2>/dev/null)"; done' > /tmp/socinfo.txt 2>&1
        if scp -o ConnectTimeout=5 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null $H:/tmp/registry.tar.gz /tmp/registry.tar.gz >/dev/null 2>&1 && [ -s /tmp/registry.tar.gz ]; then
            echo "REGISTRY_FETCHED"
            ok=1
            break
        else
            echo "SCP_FAIL try=$i"
        fi
    fi
    sleep 3
done
echo "=== socinfo ==="
cat /tmp/socinfo.txt 2>/dev/null | head -40
echo "=== registry ==="
ls -la /tmp/registry.tar.gz 2>/dev/null
[ $ok -eq 1 ] && tar tzf /tmp/registry.tar.gz | head -5 && tar tzf /tmp/registry.tar.gz | wc -l
echo DONE ok=$ok
