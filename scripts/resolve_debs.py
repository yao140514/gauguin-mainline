# 离线解析 Ubuntu arm64 包依赖闭包（不执行 arm64 代码、不联网）
# 用法: python3 resolve_debs.py <rootfs目录> <索引目录> <输出清单> <包名...>
import gzip
import os
import re
import sys


def parse_packages(path):
    out = {}
    with gzip.open(path, "rt", errors="replace") as f:
        cur = {}
        for line in f:
            if line.strip() == "":
                if cur.get("Package"):
                    out[cur["Package"]] = cur
                cur = {}
                continue
            if line[0] in " \t":      # 续行（Description 等）
                continue
            k, _, v = line.partition(":")
            cur[k.strip()] = v.strip()
    if cur.get("Package"):
        out[cur["Package"]] = cur
    return out


def installed_set(root):
    res = set()
    st = os.path.join(root, "var/lib/dpkg/status")
    with open(st, errors="replace") as f:
        cur = {}
        for line in f:
            if line.strip() == "":
                if cur.get("Package") and "(installed)" in cur.get("Status", ""):
                    res.add(cur["Package"])
                cur = {}
                continue
            if line[0] in " \t":
                continue
            k, _, v = line.partition(":")
            cur[k.strip()] = v.strip()
    if cur.get("Package") and "(installed)" in cur.get("Status", ""):
        res.add(cur["Package"])
    return res


idx = {}
for name in os.listdir(sys.argv[2]):
    if name.endswith("Packages.gz"):
        idx.update(parse_packages(os.path.join(sys.argv[2], name)))

root, outfile, wanted = sys.argv[1], sys.argv[3], sys.argv[4:]
have = installed_set(root)
sel = {}
queue = list(wanted)


def deps_of(pkg):
    d = pkg.get("Pre-Depends", "") + ", " + pkg.get("Depends", "")
    for item in d.split(","):
        item = item.strip()
        if not item:
            continue
        # 去掉架构限定/版本约束
        item = re.sub(r"\[[^\]]*\]", "", item)
        item = re.sub(r"\([^)]*\)", "", item)
        alts = [a.strip() for a in item.split("|")]
        yield alts


while queue:
    name = queue.pop()
    if name in have or name in sel:
        continue
    pkg = idx.get(name)
    if not pkg:
        continue
    if pkg.get("Architecture") not in ("arm64", "all"):
        continue
    sel[name] = pkg
    for alts in deps_of(pkg):
        for a in alts:
            if a in have or a in sel:
                break
            if a in idx and idx[a].get("Architecture") in ("arm64", "all"):
                queue.append(a)
                break

lines = []
total = 0
for name, p in sorted(sel.items()):
    lines.append(p["Filename"])
    total += int(p.get("Size", 0))

with open(outfile, "w") as f:
    f.write("\n".join(lines) + "\n")

print("需要下载 %d 个包，约 %.1f MB" % (len(lines), total / 1048576.0))
print("清单: %s" % outfile)
