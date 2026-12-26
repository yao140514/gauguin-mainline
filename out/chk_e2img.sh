#!/bin/bash
ssh -o ConnectTimeout=8 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null root@192.168.0.45 'ps auxww | grep -E "e2image|rootfs_img" | grep -v grep | head -4; ls -la /home/gauguin/rootfs.img 2>/dev/null; du -h /home/gauguin/rootfs.img 2>/dev/null; df -h / | tail -1; date' 2>&1 | tail -10
