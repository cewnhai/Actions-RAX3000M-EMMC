#!/usr/bin/env python3
# 猫点饭仪表盘存储改显示 p7 大分区：上游 snapshot.uc 写死 overlay、无配置项
# 用法: python3 patch-maofan.py <snapshot.uc 路径>
import sys

p = sys.argv[1]
s = open(p).read()
old = "storage: info.root ? { bavail: info.root.avail, btotal: info.root.total, frsize: 1024 } : null,"
assert old in s, "snapshot.uc storage line not found, upstream changed"
s = s.replace(old, "storage: storage,")
anchor = "let response = {"
assert anchor in s, "snapshot.uc response anchor not found"
inject = (
    "let storage_path = trim('' + (cfg.get('maofan', 'main', 'storage_path') ?? '/mnt/mmcblk0p7'));\n"
    "let storage = null;\n"
    "if (match(storage_path, /^\\/[A-Za-z0-9_\\/-.]+$/) &&\n"
    "    length(trim(command(\"grep -q ' \" + storage_path + \" ' /proc/mounts && echo ok\")))) {\n"
    "    let df = split(trim(command(\"df -k '\" + storage_path + \"' 2>/dev/null | awk 'NR==2{print $2, $4}'\")), /\\s+/);\n"
    "    if (length(df) >= 2 && +df[0] > 0)\n"
    "        storage = { bavail: +df[1], btotal: +df[0], frsize: 1024 };\n"
    "}\n"
    "if (!storage && info.root)\n"
    "    storage = { bavail: info.root.avail, btotal: info.root.total, frsize: 1024 };\n"
)
s = s.replace(anchor, inject + anchor, 1)
open(p, "w").write(s)
print("maofan snapshot.uc patched: storage -> /mnt/mmcblk0p7")
