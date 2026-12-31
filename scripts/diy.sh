#!/bin/bash
# 24.10 版 diy.sh（feeds install 后、cwd=openwrt 执行）
# set -e + 关键 sed 后 grep 断言：上游改了默认值导致匹配不到时
# 编译直接失败报错，而不是静默出一个 LAN/密码/源不对的固件（审计 2026-12-31）
set -e

# 默认 LAN 192.168.5.1
# 注意：新源码 config_generate 默认已是 192.168.6.1（padavanonly 改的），不再是 192.168.1.1，
# 旧 sed 's/192.168.1.1/.../' 在新源码匹配不到，必须改下面这行
sed -i 's/192.168.6.1/192.168.5.1/g' package/base-files/files/bin/config_generate
grep -q '192.168.5.1' package/base-files/files/bin/config_generate || { echo "LAN IP sed failed: config_generate has no 192.168.5.1"; exit 1; }

# root 空密码：新源码 etc/shadow 已是 root:::（空），此行保留作保险，路径不变
sed -i 's/^root:[^:]*:/root::/' package/base-files/files/etc/shadow
grep -q '^root::' package/base-files/files/etc/shadow || { echo "root empty-password sed failed"; exit 1; }

# 默认源上海交大：路径不变，新源码 99-default-settings-chinese 仍含 mirrors.vsean.net/openwrt
sed -i "s,mirrors.vsean.net/openwrt,mirrors.sjtug.sjtu.edu.cn/immortalwrt,g" package/emortal/default-settings/files/99-default-settings-chinese
grep -q 'mirrors.sjtug.sjtu.edu.cn/immortalwrt' package/emortal/default-settings/files/99-default-settings-chinese || { echo "mirror sed failed"; exit 1; }

# 猫点饭设为默认主题：上游自带 30-luci-theme-maofan 只注册 luci.themes.Maofan、不设默认，
# 故自加 uci-defaults（编号 99 保证在 30 之后执行）。workflow 的「导入补丁和配置」步会
# 把仓库 files/ 移到 openwrt/files，文件见 prep 的 files/etc/uci-defaults/99-set-maofan-default，
# 推送时放到仓库 files/etc/uci-defaults/ 下即可，此处不再重复写。

# 已删除旧版三组 patch（21_ethinfo.js 替换、ca-certificates Makefile 替换、
# iptables/netfilter patch）：均为 21.02/Passwall 时代补丁，新源码对应文件已是新版，
# 强行覆盖会降级/打不上。见核查报告不确定项。

# 猫点饭仪表盘存储改显示 p7 的 patch 已回退删除（2026-12-12）：
# scripts/patch-maofan.py 注入的 ucode 正则 /^\/[A-Za-z0-9_\/-.]+$/ 中，
# 字符组里的 "\/-." 构成从 "/"(0x2F) 到 "."(0x2E) 的倒序范围，ucode 解析
# 整个 snapshot.uc 时即报错，rpcd 的 maofan snapshot 接口直接不可用，
# 首页报“数据更新失败，数据接口不可用”且空白（run #6/#7 实测；无 patch 的
# run #5 首页正常）。回退后仪表盘恢复只显示系统分区，p7 仍由 99 号脚本
# 自动挂载到 /mnt/mmcblk0p7，在 Harbor 文件管理里可见。
# 注意：仓库里的 scripts/patch-maofan.py 也要一并删除（push-files 删不了
# 文件，须在 GitHub 网页上删，或 git rm 后推送），只改这里不够。

# sysupgrade tar 目录名对齐 board_name(cmcc,rax3000m-emmc)，否则 LuCI 校验
# 找不到 sysupgrade-cmcc_rax3000m-emmc/CONTROL，每次报 invalid sysupgrade
# file 只能强制更新（2026-12-13 源码核实；SUPPORTED_DEVICES 上游本就有）
# 先查后插：上游将来自己加了 BOARD_NAME 时不重复插入（make 后定义覆盖前定义）
grep -q 'BOARD_NAME := cmcc_rax3000m-emmc' target/linux/mediatek/image/filogic.mk || \
    sed -i '/SUPPORTED_DEVICES += cmcc,rax3000m-emmc/a\  BOARD_NAME := cmcc_rax3000m-emmc' target/linux/mediatek/image/filogic.mk
grep -q 'BOARD_NAME := cmcc_rax3000m-emmc' target/linux/mediatek/image/filogic.mk || { echo "BOARD_NAME insert failed"; exit 1; }

# iwinfo_mtk.c UCI 字符串 use-after-free：mtk_dev2phy 返回已释放的 phy 指针，
# hwmodelist/htmodelist free 后再 strcmp，间歇打崩 rpcd（点无线编辑强退）。
# 移植 SuperKali immortalwrt-mt798x-rebase 57a5ed5 + dea037c（scan 越界）。
# 上游若已修（旧签名消失）则跳过；旧签名在但补丁打不上就报错停编译。
if grep -q 'static const char \*mtk_dev2phy' package/network/utils/iwinfo/src/iwinfo_mtk.c; then
    patch -p1 < "$GITHUB_WORKSPACE/patches/iwinfo-mtk-uaf.patch" || { echo "iwinfo UAF patch failed"; exit 1; }
    patch -p1 < "$GITHUB_WORKSPACE/patches/iwinfo-mtk-scan.patch" || { echo "iwinfo scan patch failed"; exit 1; }
fi
