import pathlib

p = pathlib.Path('/home/yao14/gauguin/scripts/build-gauguin.sh')
s = p.read_text()

anchor = "# 天马 NT36672C 面板驱动在 7.3.8 被上游移除"
block = (
    "# 应用安装支持：squashfs/overlay/fuse/AppArmor 全部内建（rootfs 无 /lib/modules）\n"
    "./scripts/config --enable SQUASHFS --enable SQUASHFS_ZLIB --enable SQUASHFS_XZ \\\n"
    "    --enable SQUASHFS_ZSTD --enable SQUASHFS_LZO --enable SQUASHFS_LZ4 \\\n"
    "    --enable OVERLAY_FS --enable FUSE_FS \\\n"
    "    --enable SECURITY_APPARMOR\n"
    "./scripts/config --set-str LSM \"landlock,lockdown,yama,loadpin,safesetid,apparmor,selinux,smack,tomoyo,ipe,bpf\"\n"
)

if 'SQUASHFS_ZSTD' not in s:
    i = s.index(anchor)
    s = s[:i] + block + s[i:]
    p.write_text(s)
    print('build script updated with app support configs')
else:
    print('already present')
