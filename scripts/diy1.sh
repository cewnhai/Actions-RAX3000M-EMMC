#!/bin/bash

# Add a feed source

cd package
git clone https://github.com/kkstone/7zz-openwrt.git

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
git clone --depth 1 https://github.com/aquariuspj/luci-app-thunder.git
git clone --depth 1 https://github.com/anothaDev/luci-theme-vantage.git
