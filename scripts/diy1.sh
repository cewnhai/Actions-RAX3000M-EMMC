#!/bin/bash
# 24.10 版 diy1.sh：在 openwrt/package/ 下拉取第三方包（workflow 在 feeds update 前执行本脚本，cwd=openwrt）
# set -e：任一 clone/cp 失败立即停编译，不再静默缺插件出包（审计 2026-12-31）
set -e
cd package

# sparse clone helper: $1 repo, $2 branch, $3 subdir in repo, $4 dest dir
git_sparse_clone() {
  git clone --depth 1 -b "$2" --single-branch --filter=blob:none --sparse "$1" "$4.tmp"
  (cd "$4.tmp" && git sparse-checkout set "$3")
  mv "$4.tmp/$3" "$4"
  rm -rf "$4.tmp"
}

# ddnsto
git_sparse_clone https://github.com/linkease/nas-packages-luci main luci/luci-app-ddnsto luci-app-ddnsto
git_sparse_clone https://github.com/linkease/nas-packages master network/services/ddnsto ddnsto

# OpenClash
git_sparse_clone https://github.com/vernesong/OpenClash master luci-app-openclash luci-app-openclash

git clone --depth 1 https://github.com/ntlf9t/luci-app-easymesh.git
git clone --depth 1 https://github.com/destan19/OpenAppFilter.git
git clone --depth 1 https://github.com/sbwml/luci-app-openlist2.git openlist
git clone --depth 1 https://github.com/sirpdboy/luci-app-taskplan.git
git clone --depth 1 https://github.com/sbwml/luci-app-xunlei.git
git clone --depth 1 https://github.com/destan19/luci-app-harbor-file.git

# 猫点饭 MaoFan：按上游 README，packages/* 复制到 package/maofan/
git clone --depth 1 https://github.com/huladabang/luci-theme-maofan.git maofan-src
mkdir -p maofan
cp -r maofan-src/packages/* maofan/
rm -rf maofan-src

# vantage 主题（24.10 支持；只取主题包，默认仍猫点饭，见 99 号 uci-defaults 覆盖）
git clone --depth 1 https://github.com/anothaDev/luci-theme-vantage.git vantage-src
cp -r vantage-src/luci-theme-vantage ./luci-theme-vantage
rm -rf vantage-src

# 注：7zz-openwrt 未拉取（见核查报告：旧配置无 7zz 符号选中，
# 24.10 feeds 自带 p7zip，如编译报缺 7z 再加回 kkstone/7zz-openwrt 一行）

# Design 主题（0x676e67，老 Lua 模板，24.10 可能显示异常，默认不启用）
git clone --depth 1 https://github.com/0x676e67/luci-theme-design.git luci-theme-design
