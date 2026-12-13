/*
 * consolehub - 一个 shell，多路复用输出到 telnet 客户端
 *
 * 目的：在 initramfs 里提供真正可用的 telnet console。
 *  - 在 pty 上起唯一一个 /bin/sh -i（有控制终端，job control 正常）
 *  - 监听 TCP 23，支持多客户端并发
 *  - 把 shell 输出广播给所有客户端，把客户端输入（过滤 telnet IAC 后）写回 pty
 *  - shell 退出自动重建 pty 并重启
 *
 * 参考 k50v1 移植里的 consolehub 设计。
 */
#define _GNU_SOURCE
#include <arpa/inet.h>
#include <errno.h>
#include <fcntl.h>
#include <netinet/in.h>
#include <poll.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/socket.h>
#include <sys/wait.h>
#include <termios.h>
#include <unistd.h>

#define MAX_CLIENTS 8
#define PORT 23

static int ptm = -1;
static int clients[MAX_CLIENTS];
static int nclients;
static pid_t shell_pid = -1;

static const unsigned char hello[] = {
	255, 251, 1,	/* IAC WILL ECHO */
	255, 251, 3,	/* IAC WILL SGA */
	255, 253, 3,	/* IAC DO   SGA */
};

static void set_nonblock(int fd)
{
	int f = fcntl(fd, F_GETFL, 0);

	if (f >= 0)
		fcntl(fd, F_SETFL, f | O_NONBLOCK);
}

static void write_all(int fd, const char *buf, int len)
{
	int off = 0;

	while (off < len) {
		ssize_t n = write(fd, buf + off, len - off);

		if (n > 0) {
			off += n;
			continue;
		}
		if (n < 0 && (errno == EAGAIN || errno == EWOULDBLOCK)) {
			usleep(2000);
			continue;
		}
		break;
	}
}

static void broadcast(const char *buf, int len)
{
	int i;

	for (i = 0; i < MAX_CLIENTS; i++)
		if (clients[i] >= 0)
			write_all(clients[i], buf, len);
}

static void spawn_shell(void)
{
	char *slave;
	pid_t pid;
	int sfd;

	ptm = posix_openpt(O_RDWR | O_NOCTTY);
	if (ptm < 0) {
		perror("posix_openpt");
		exit(1);
	}
	if (grantpt(ptm) || unlockpt(ptm)) {
		perror("grantpt/unlockpt");
		exit(1);
	}
	slave = ptsname(ptm);
	if (!slave) {
		perror("ptsname");
		exit(1);
	}

	pid = fork();
	if (pid == 0) {
		setsid();
		sfd = open(slave, O_RDWR);
		if (sfd < 0)
			_exit(1);
		ioctl(sfd, TIOCSCTTY, 0);
		dup2(sfd, 0);
		dup2(sfd, 1);
		dup2(sfd, 2);
		if (sfd > 2)
			close(sfd);
		execl("/bin/sh", "sh", "-i", (char *)NULL);
		_exit(127);
	}
	shell_pid = pid;
	set_nonblock(ptm);
}

static void drop_client(int idx)
{
	close(clients[idx]);
	clients[idx] = -1;
}

/*
 * 过滤 telnet 协商：IAC(255) 开头的两字节/子协商全部丢弃，
 * 只把真正的按键写进 pty。返回写入 pty 的字节数。
 */
static int telnet_filter(int idx, const unsigned char *in, int len)
{
	static unsigned char out[4096];
	int i = 0, o = 0;
	static int in_iac[MAX_CLIENTS];
	static int in_sb[MAX_CLIENTS];

	while (i < len) {
		unsigned char c = in[i++];

		if (in_sb[idx]) {
			if (c == 255 && i < len && in[i] == 240) {	/* IAC SE */
				i++;
				in_sb[idx] = 0;
			}
			continue;
		}
		if (in_iac[idx]) {
			if (c == 255) {		/* IAC IAC -> 字面 0xff */
				out[o++] = 255;
				in_iac[idx] = 0;
			} else if (c == 250) {	/* IAC SB */
				in_sb[idx] = 1;
				in_iac[idx] = 0;
			} else {
				in_iac[idx] = 0;	/* WILL/WONT/DO/DONT 直接忽略 */
			}
			continue;
		}
		if (c == 255) {
			in_iac[idx] = 1;
			continue;
		}
		out[o++] = c;
	}

	if (o && ptm >= 0) {
		ssize_t n = write(ptm, out, o);

		return n > 0 ? (int)n : 0;
	}
	return 0;
}

int main(void)
{
	struct sockaddr_in addr;
	struct pollfd pfd[2 + MAX_CLIENTS];
	int lfd, i, on = 1;

	signal(SIGPIPE, SIG_IGN);
	for (i = 0; i < MAX_CLIENTS; i++)
		clients[i] = -1;

	spawn_shell();

	lfd = socket(AF_INET, SOCK_STREAM, 0);
	if (lfd < 0) {
		perror("socket");
		return 1;
	}
	setsockopt(lfd, SOL_SOCKET, SO_REUSEADDR, &on, sizeof(on));
	memset(&addr, 0, sizeof(addr));
	addr.sin_family = AF_INET;
	addr.sin_addr.s_addr = htonl(INADDR_ANY);
	addr.sin_port = htons(PORT);
	if (bind(lfd, (struct sockaddr *)&addr, sizeof(addr)) || listen(lfd, 8)) {
		perror("bind/listen");
		return 1;
	}
	set_nonblock(lfd);

	printf("consolehub: listening on :%d\n", PORT);

	for (;;) {
		int n = 0, ret;

		pfd[n].fd = ptm;
		pfd[n].events = POLLIN;
		n++;
		pfd[n].fd = lfd;
		pfd[n].events = POLLIN;
		n++;
		for (i = 0; i < MAX_CLIENTS; i++) {
			if (clients[i] < 0)
				continue;
			pfd[n].fd = clients[i];
			pfd[n].events = POLLIN;
			n++;
		}

		ret = poll(pfd, n, 1000);
		if (ret < 0 && errno != EINTR) {
			perror("poll");
			break;
		}

		/* 新连接 */
		if (pfd[1].revents & POLLIN) {
			int cfd = accept(lfd, NULL, NULL);

			if (cfd >= 0) {
				set_nonblock(cfd);
				for (i = 0; i < MAX_CLIENTS; i++)
					if (clients[i] < 0)
						break;
				if (i < MAX_CLIENTS) {
					clients[i] = cfd;
					nclients++;
					write_all(cfd, (const char *)hello, sizeof(hello));
					write_all(cfd, "\r\n", 2);
					if (ptm >= 0)
						write_all(ptm, "\n", 1);	/* 触发提示符重画 */
				} else {
					close(cfd);
				}
			}
		}

		/* shell 输出 -> 所有客户端 */
		if (pfd[0].revents & POLLIN) {
			char buf[4096];
			ssize_t r = read(ptm, buf, sizeof(buf));

			if (r > 0) {
				broadcast(buf, (int)r);
			} else if (r == 0 || (r < 0 && errno == EIO)) {
				/* shell 退出：重建 pty */
				int st;

				close(ptm);
				if (shell_pid > 0)
					waitpid(shell_pid, &st, WNOHANG);
				spawn_shell();
				printf("consolehub: shell exited, respawned\n");
			}
		}

		/* 客户端输入 -> pty */
		{
			int k = 2;

			for (i = 0; i < MAX_CLIENTS; i++) {
				unsigned char buf[2048];
				ssize_t r;

				if (clients[i] < 0)
					continue;
				if (!(pfd[k].revents & (POLLIN | POLLHUP | POLLERR))) {
					k++;
					continue;
				}
				r = read(clients[i], buf, sizeof(buf));
				if (r <= 0) {
					drop_client(i);
				} else {
					telnet_filter(i, buf, (int)r);
				}
				k++;
			}
		}
	}

	return 0;
}
