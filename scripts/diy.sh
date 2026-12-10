#!/bin/bash
# 24.10 版 diy.sh（feeds install 后、cwd=openwrt 执行）

# 默认 LAN 192.168.5.1
# 注意：新源码 config_generate 默认已是 192.168.6.1（padavanonly 改的），不再是 192.168.1.1，
# 旧 sed 's/192.168.1.1/.../' 在新源码匹配不到，必须改下面这行
sed -i 's/192.168.6.1/192.168.5.1/g' package/base-files/files/bin/config_generate

# root 空密码：新源码 etc/shadow 已是 root:::（空），此行保留作保险，路径不变
sed -i 's/^root:[^:]*:/root::/' package/base-files/files/etc/shadow

# 默认源上海交大：路径不变，新源码 99-default-settings-chinese 仍含 mirrors.vsean.net/openwrt
sed -i "s,mirrors.vsean.net/openwrt,mirrors.sjtug.sjtu.edu.cn/immortalwrt,g" package/emortal/default-settings/files/99-default-settings-chinese

# 猫点饭设为默认主题：上游自带 30-luci-theme-maofan 只注册 luci.themes.Maofan、不设默认，
# 故自加 uci-defaults（编号 99 保证在 30 之后执行）。workflow 的「导入补丁和配置」步会
# 把仓库 files/ 移到 openwrt/files，文件见 prep 的 files/etc/uci-defaults/99-set-maofan-default，
# 推送时放到仓库 files/etc/uci-defaults/ 下即可，此处不再重复写。

# 已删除旧版三组 patch（21_ethinfo.js 替换、ca-certificates Makefile 替换、
# iptables/netfilter patch）：均为 21.02/Passwall 时代补丁，新源码对应文件已是新版，
# 强行覆盖会降级/打不上。见核查报告不确定项。

# 猫点饭仪表盘存储改显示 p7（patch 源码 snapshot.uc，失败则编译报错提醒上游变更）
python3 "$GITHUB_WORKSPACE/scripts/patch-maofan.py" package/maofan/maofan-data/root/usr/share/maofan/snapshot.uc
