import pathlib, shutil

p = pathlib.Path('/home/yao14/gauguin/patches/initramfs-init')
bak = p.with_name(p.name + '.bak-wdt')
if not bak.exists():
    shutil.copy2(p, bak)
s = p.read_text()

if 'wdt-feed.service' in s:
    print('already patched')
else:
    # 1) 早期喂狗（devtmpfs 挂载后）
    anchor1 = '# 挂载 userdata，优先用其中的 ubuntu.img（loop），保留分区内其它数据'
    ins1 = '''# 早期喂狗（防 30s 硬件看门狗复位）
if [ -e /dev/watchdog ]; then
    (while true; do echo 1 > /dev/watchdog; sleep 2; done) >/dev/null 2>&1 &
fi
'''
    if anchor1 not in s:
        raise SystemExit('anchor1 not found')
    s = s.replace(anchor1, ins1 + anchor1, 1)

    # 2) switch_root 前在 rootfs 中预置喂狗服务与禁挂起
    anchor2 = '        kill -9 -1 2>/dev/null'
    ins2 = '''        # 预置喂狗服务与禁挂起（防 30s watchdog 复位 / 空闲挂起）
        if [ -d /newroot/etc/systemd/system ]; then
            cat > /newroot/etc/systemd/system/wdt-feed.service <<'EOF'
[Unit]
Description=Hardware watchdog feeder
[Service]
ExecStart=/bin/sh -c 'while true; do echo 1 > /dev/watchdog; sleep 2; done'
Restart=always
[Install]
WantedBy=multi-user.target
EOF
            mkdir -p /newroot/etc/systemd/system/multi-user.target.wants
            ln -sf /etc/systemd/system/wdt-feed.service /newroot/etc/systemd/system/multi-user.target.wants/wdt-feed.service
            mkdir -p /newroot/etc/systemd/sleep.conf.d
            printf "[Sleep]\\nAllowSuspend=no\\nAllowHibernation=no\\nAllowSuspendThenHibernate=no\\nAllowHybridSleep=no\\n" > /newroot/etc/systemd/sleep.conf.d/disable-sleep.conf
            for t in sleep.target suspend.target hibernate.target hybrid-sleep.target; do ln -sf /dev/null /newroot/etc/systemd/system/$t; done
            if [ ! -e /newroot/etc/rc.local ]; then
                printf '#!/bin/sh\\n(while true; do echo 1 > /dev/watchdog; sleep 2; done) >/dev/null 2>&1 &\\nexit 0\\n' > /newroot/etc/rc.local
                chmod 755 /newroot/etc/rc.local
            fi
        fi

'''
    if anchor2 not in s:
        raise SystemExit('anchor2 not found')
    s = s.replace(anchor2, ins2 + anchor2, 1)
    p.write_text(s)
    print('patched initramfs-init (wdt-feed + early feed + sleep mask)')
print('DONE')
