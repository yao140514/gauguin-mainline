#!/bin/bash
# 注册 aarch64 binfmt（qemu-user-static），带内建校验，失败自动禁用避免 WSL 无法执行程序
E=/proc/sys/fs/binfmt_misc/qemu-aarch64
R=/proc/sys/fs/binfmt_misc/register

# 网络：默认路由改走真实网卡，绕开代理 fake-ip
ip route del default via 198.18.0.2 dev eth0 2>/dev/null
ip route replace default via 192.168.0.1 dev eth3 metric 1 2>/dev/null
echo "route: $(ip route | head -1)"

echo -1 > "$E" 2>/dev/null
rm -f "$E" 2>/dev/null

printf '%s' ':qemu-aarch64:M::\x7f\x45\x4c\x46\x02\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x02\x00\xb7\x00:\xff\xff\xff\xff\xff\xff\xff\x00\xff\xff\xff\xff\xff\xff\xff\xff\xfe\xff\xff\xff:/usr/bin/qemu-aarch64-static:F' > "$R"

# 只用 shell 内建做校验，避免在 binfmt 可能损坏时执行外部程序
magic=""
while read -r k v; do
	[ "$k" = "magic" ] && magic="$v"
done < "$E"

case "$magic" in
7f454c460201010000000000000000000200b700*)
	echo "binfmt OK"
	;;
*)
	echo "binfmt BAD (magic=$magic) -> disabled"
	echo -1 > "$E"
	exit 1
	;;
esac
