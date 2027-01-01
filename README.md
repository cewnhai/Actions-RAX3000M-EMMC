# Actions-rax3000m-emmc
使用 GitHub Actions 在线编译定制 CMCC RAX3000M eMMC version 的 immortalwrt-mt798x 固件

## 固件特性
使用 [padavanonly](https://github.com/padavanonly) 的 [immortalwrt-mt798x-6.6](https://github.com/padavanonly/immortalwrt-mt798x-6.6) 项目仓库，'openwrt-24.10-6.6' 分支源码编译（OpenWrt 24.10），无线使用 mtwifi 原厂无线驱动，内核版本 6.6.x。原 hanwckf immortalwrt-mt798x 21.02 版已停用。


固件默认选中软件包
`f2fsck, losetup, mkf2fs, kmod-fs-f2fs, kmod-mmc` 等

添加集成软件包
`luci-app-ddnsto, luci-app-easymesh, luci-app-oaf, luci-app-openlist2, luci-app-taskplan, luci-app-ttyd（免密，打开直接进 root 终端，勿把 7681 映射公网）, luci-app-xunlei, luci-app-openclash, luci-app-harbor-file, luci-app-mwan3, luci-app-irqbalance（中断均衡）, luci-theme-maofan（猫点饭）, luci-theme-argon, luci-theme-vantage、luci-theme-material、luci-theme-design（老 Lua 模板，24.10 可能显示异常）`

> 默认主题为猫点饭 `luci-theme-maofan`（含 luci-app-maofan / maofan-data / maofan-stun），另带 Argon（浅色模式在 Argon 设置里选）、Vantage 和 bootstrap 回退，三主题并存、默认猫点饭。
>
> 注意：`luci-app-easymesh` 基于 batman-adv + 802.11s，需要开源无线驱动，与本固件的 mtwifi 原厂驱动可能不兼容，组网功能未验证；网速控制 `luci-app-eqos-mtk`、DDNS-GO 已按需删除。WiFi 名双频同名「十三幺」（全新刷机无密码；保留配置升级保留用户已设的 WiFi 名与密码）。OpenClash 插件为 vernesong master 最新版，编译时自动内置 MetaCubeX/mihomo 最新内核（clash_meta）。第七分区 p7 自动挂载到 /mnt/mmcblk0p7，在 Harbor 文件管理里可见；猫点饭仪表盘只显示系统分区（曾尝试 patch 仪表盘改显示 p7，结果把数据接口弄坏导致首页空白，已回退，见下方「已知问题」）。
>
> 终端插件 `luci-app-ttyd` 已集成，菜单在 系统 → TTYD 终端，可在网页里直接开 SSH 终端。
> 分流与中断均衡默认开启：packet steering（`network.globals.packet_steering=1`，收包软中断双核分发）+ irqbalance（硬件中断双核均衡，LuCI 服务 → irqbalance 可看/关）。MT7981 双核 A53 + mtwifi/warp 硬件卸载下不冲突：卸载的流走硬件转发不经 CPU，steering 只分发未卸载流的收包处理，同机型 RAX3000M 固件有并开先例；效果待真机验证，关掉在 LuCI 网络 → 接口 → 全局网络选项（分流）与服务 → irqbalance，关后保留配置升级不会强开。
>
> 性能默认（2027-01-01 加入，各带独立标记、只套用一次，之后用户改动升级不覆盖）：OpenClash 运行模式默认 TUN（`en_mode` 加 `-tun` 后缀，保留原 fake-ip/redir-host 的 DNS 维度，`kmod-tun` 固件已含，订阅与苹果 DIRECT 等自定义规则不受影响；改回在 LuCI 服务 → OpenClash → 模式设置）；CPU 调速写 `performance`（MT7981 无 DVFS/cpufreq、频率由 BL2 固定 1.3GHz 全速运行，`scaling_governor` 节点通常不存在，脚本做存在性守卫并写入 `/etc/rc.local` 每次开机执行，关闭即删 rc.local 里含 `scaling_governor` 的那行）；无线固定频宽 5G 80MHz（`htmode=HE80`）、2.4G 20MHz（`htmode=HE20`），信道不固定——双 STA 上行时同射频 AP 信道跟随上游，强行固定会断上行，故 `channel` 保持 auto/跟随，改频宽在 LuCI 网络 → 无线编辑对应频段。
>
> 首启脚本（99 号）带守卫：主题、采集器开关、会话超时、p7 挂载、TTYD 免密、分流/中断均衡等默认只在全新刷机首次套用，用户手动改过的值在保留配置升级后不被覆盖；保留清单与 p7 隧道备份每次开机仍执行。OpenClash 保留清单只留 `config/`（订阅/节点）和 `custom/`（自定义规则，如苹果域名 DIRECT），不留 `rule_provider/`、`proxy_provider/` 和核心——大文件备份会撑爆 /tmp 导致 LuCI 保留更新失败，核心固件已内置、规则集开机自动重新下载；旧清单里的大文件条目首启时自动清掉。



## 使用说明
在 Actions 选择该工作流手动点击 Run workflow 执行编译，等待固件编译完成上传至 releases 发布即可下载

### 默认登录信息

- 管理地址：`192.168.5.1`
- 用户名：`root`
- 密码：空（首次登录后请自行设置密码）

> 上面是固件的默认 LAN 地址；进入 U-Boot 刷机时仍使用 `192.168.1.1`，见下方「如何刷入」。

### 配置说明
- 默认 LAN IP 为 `192.168.5.1`，默认账户名为 `root`、密码为空，均可在 `scripts/diy.sh` 处修改

- 如需添加自定义 Feeds 可在 `scripts/diy1.sh` 处修改

- 需要取消集成或添加其他软件包可在 `configs/rax3000m-emmc_mtksdk.config` 处参考注释内容自行修改或添加配置选项

- 无线控制界面使用 mtwifi-cfg（OpenWrt 原生 LuCI 界面），新源码 defconfig 默认即如此

- 默认构建 eeprom 替换为 H3C NX30 Pro 提取版本（来自 [237大佬](https://www.right.com.cn/forum/?364126) 提取）以增大无线功率，**原厂 eeprom 无线信号 2.4G: 23dBm, 5G: 22dBm；替换 nx30pro_eeprom 后 2.4G: 25dBm, 5G: 24dBm**。如需恢复使用默认 eeprom 请在 Run workflow 时取消勾选 “Use nx30pro eeprom”，或在 workflow 配置文件中将 `USE_NX30PRO_EEPROM` 中 `default: true` 的 true 改为 false，重新编译刷入使用  
  > eMMC 设备读取 eeprom 方式与 nand 闪存设备不同，所以修改方式也不同。其他设备包括 CMCC RAX3000M nand 版本若希望使用高功率 eeprom 可直接改用 237 的 https://github.com/padavanonly/immortalwrt-mt798x 仓库源码编译，或参考 https://github.com/padavanonly/immortalwrt-mt798x/commit/32ccfa4af7cd8eb6193c0394a06f5d32ac49c1f7 进行修改

- 编译默认同时出 26 MHz 与 52 MHz 两个版本（FREQ 默认 both，见下），52 MHz 下闪存读写速率相较 26 MHz 下翻倍，可达到 40MB/s 以上，**但部分机器因闪存体质差异，使用 52 MHz 闪存频率固件可能会出现 I/O 报错 (`dmesg | grep error` 查看)，无法正常使用，甚至可能无法启动**，你可以在 [Releases](https://github.com/cewnhai/Actions-RAX3000M-EMMC/releases) 处查找不同闪存频率固件。新源码 DTS 默认 52MHz，26MHz 版本在编译时降频；Run workflow 时 FREQ 选项可选 26 / 52 / both，默认 both（26MHz 与 52MHz 同时并行编译两个版本）；每周四北京时间 16:00 定时编译，同样双版本。编译产物文件名带日期时间节点（时分秒，如 -20261211-053145），下载不覆盖旧文件

## 双宽带 WiFi 上行（mwan3）
家里两条宽带（移动、联通），隔房间无法拉网线时用 WiFi 上行：2.4G 收一条、5G 收另一条，本机再发「十三幺」给手机。固件已集成 `luci-app-mwan3`（mwan3 2.11.16），98 号开机脚本预建了两个上行接口 `wwan`（2.4G 用）/`wwanb`（5G 用，DHCP），并把 mwan3 默认配置指向它们、启用 `wanb`；默认策略 `balanced` 为两条 1:1 负载均衡（`wan_m1_w3` + `wanb_m1_w3`），`wan_wanb` 策略为移动主、联通用备的故障转移（包自带配置里没有名为 `failover` 的策略，故障转移靠 metric 实现）。双 WiFi 上行是可选功能：不连上游 WiFi 时 `wwan`/`wwanb` 拿不到地址，mwan3 判它们离线，流量照常走有线 WAN，不影响平时使用。上游 SSID/密码不写进固件，需刷机后在 LuCI 里填：

1. 先用有线或另一频段连路由器再操作（中继扫描会断开同频段已关联设备）；两个频段的虚拟接口不要一次同时新增，分两次做（mtwifi-cfg 已知问题，一次加两个 vif 可能死锁）。
2. 网络 → 无线 → 2.4G 频段点「扫描」，选中移动宽带的 WiFi →「加入网络」，不要勾「替换/Replace」（勾了会删掉本机 AP），接口选 `wwan`，填密码（上行是 WPA2/WPA3 混合加密时先选 WPA2-PSK，SAE 混合握手失败反复重扫会让本机 AP beacon 反复熄灭），保存应用。
3. 同样在 5G 频段扫描加入联通宽带的 WiFi，接口选 `wwanb`，保存应用。
4. 网络 → 多线负载均衡（mwan3）：确认 `wwan`、`wwanb` 两个接口在线，默认规则走 `balanced`；想主备切换时把默认规则改成 `wan_wanb`。

> STA+AP 并存待实测：驱动层面支持已证实（padavanonly defconfig 开了 `CONFIG_MTK_APCLI_SUPPORT=y`，mtwifi-cfg 支持 apcli 中继、AP/APCLI 模式、最多 16 个 MBSSID；MT7981 同芯片多起 AP+STA 中继案例），但 padavanonly 24.10-6.6 + RAX3000M 本机实测尚未证实。已知坑：STA+AP 同频时吞吐约减半、AP 信道跟随上行、扫描期间同频设备断开。若同频 STA+AP 起不来或不稳定，fallback：STA 占一个频段、该频段不发 AP，另一个频段纯发 AP；再不行改回有线 WAN。

## 如何刷入
参考 https://t.me/nanopi_r2s/637 刷入单分区版 GPT BL2 FIP, 再通过 custom U-Boot 刷写 sysupgrade.bin 固件
> 已增加 CMCC RAX3000M eMMC 版 U-Boot，GPT BL2 FIP 刷入方式如下：
> ```
> dd if=mt7981-cmcc_rax3000m-emmc-gpt.bin of=/dev/mmcblk0 bs=512 seek=0 count=34 conv=fsync
> echo 0 > /sys/block/mmcblk0boot0/force_ro
> dd if=/dev/zero of=/dev/mmcblk0boot0 bs=512 count=8192 conv=fsync
> dd if=mt7981-cmcc_rax3000m-emmc-bl2.bin of=/dev/mmcblk0boot0 bs=512 conv=fsync
> dd if=/dev/zero of=/dev/mmcblk0 bs=512 seek=13312 count=8192 conv=fsync
> dd if=mt7981-cmcc_rax3000m-emmc-fip.bin of=/dev/mmcblk0 bs=512 seek=13312 conv=fsync
> ```
> 对应 ImmortalWrt CMCC RAX3000M eMMC version (custom U-Boot layout)、Q-WRT、及其他 eMMC 单分区版固件。

路由器进入 uboot 需要手动设置本机 IP 192.168.1.100 网关 192.168.1.1 DNS 192.168.1.1，新版 custom U-Boot 已支持 DHCP，浏览器输入 `192.168.1.1` 进入 Web-UI 刷写固件，所有文件可在 https://firmware.download.immortalwrt.eu.org/uboot/mediatek 获取

## 已知问题与修复（run #7 之后）
- **首页「数据更新失败，数据接口不可用」（run #6/#7）**：根因是 `scripts/patch-maofan.py` 往猫点饭 `snapshot.uc` 里注入的 ucode 正则 `/^\/[A-Za-z0-9_\/-.]+$/` 写错了——字符组里的 `\/-.` 是从 `/`（0x2F）到 `.`（0x2E）的倒序范围，ucode 解析整个文件时即报错，rpcd 的 maofan snapshot 接口直接不可用，首页空白、其他 LuCI 页面正常；无 patch 的 run #5 首页正常，时间点也对得上。本轮已彻底回退该 patch（`diy.sh` 里删掉调用，`scripts/patch-maofan.py` 也要从仓库删除），仪表盘恢复只显示系统分区，p7 仍自动挂载、在 Harbor 文件管理里可见。不要再用“改 snapshot.uc 显示 p7”的方案，除非先在真机上验证正则与接口返回。
- **LuCI 后台放几分钟就提示登录超时**：默认会话不活动超时只有 3600 秒（`luci.sauth.sessiontime`，注意选项名是 sessiontime 不是 sessiontimeout），标签页切后台后页面停止轮询、计时就一直走。本轮 99 号脚本把它改成 86400 秒（24 小时）。验证：SSH 执行 `uci get luci.sauth.sessiontime` 应为 `86400`；登录后把标签页放后台，24 小时内不应再掉登录；`ubus call session list` 可看会话剩余时间。0 在 rpcd 源码里代表不设失效定时器，但 rpcd 重载/冻结恢复会话时有被立即销毁的风险，且论坛有设超大值后无法登录、只能硬重置的先例，故不用 0。
- **多窗口登录不限**：`luci.sauth.sessionlimit` 这个选项在 OpenWrt 24.10 的 LuCI（dispatcher.uc）与 rpcd（session.c）里都不存在，会话数量没有任何上限，之前“登三遍报密码错”是上面那条会话超时（叠加 2.4G/5G 同名漫游）造成的，不是窗口数上限。
- **点无线「编辑」弹「会话已过期」强退**：根因是 iwinfo_mtk.c 的 UCI 字符串 use-after-free（查 radio 名时释放后使用，间歇打崩 rpcd，会话随之失效，`pidof rpcd` 进程号涨到上万即是证据；关采集器/cli 只是减少触发，真机实测采集器关后点编辑仍崩）。修复：diy.sh 移植 SuperKali 修复提交 57a5ed5+dea037c 给 iwinfo_mtk.c 打补丁，99 号脚本默认关采集器 `collector='0'` 保留为缓解（代价：仪表盘历史曲线/单设备速率无数据，实时显示正常；恢复采集器改回 `collector='1'`）；`wifi_query` 默认 `auto`（cli 解析不了 mtwifi 关联名单、客户端全误判有线，2026-12-21 真机实测改回 auto 后无线台数正确、连点编辑 pid 稳定不强退）。另：sysupgrade 校验失败须强制更新的问题已修（diy.sh 插入 `BOARD_NAME := cmcc_rax3000m-emmc` 对齐 board_name），新包应可直接过校验，待刷机确认。Release 里不再附带 mt7981/mt7986/mt7988 的 bl2 引导文件（救砖才用，日常刷机只下 squashfs-sysupgrade）。
- **管理员密码问题用户已确认是自己设置错误**，本轮未改密码相关逻辑。

## 注意事项
此分区布局默认不创建 eMMC 闪存最后一块 56G 大分区，你需要使用 `cfdisk /dev/mmcblk0` 为最后一块剩余空闲容量手动创建 /dev/mmcblk0p7 分区并通过 mkfs.ext4 格式化以挂载使用，此后更新刷入其他固件则无需再进行相同操作，固件可以自动挂载

## Credits
- [XiaoBinin/Actions-immortalwrt](https://github.com/XiaoBinin/Actions-immortalwrt)
- [ImmortalWrt](https://github.com/immortalwrt/immortalwrt)
- [padavanonly/immortalwrt-mt798x-6.6](https://github.com/padavanonly/immortalwrt-mt798x-6.6)
- [huladabang/luci-theme-maofan](https://github.com/huladabang/luci-theme-maofan)
- [lgs2007m/immortalwrt-mt798x-rax3000m-emmc](https://github.com/lgs2007m/immortalwrt-mt798x-rax3000m-emmc)
- [GL-iNet](https://github.com/gl-inet)
- [padavanonly](https://github.com/padavanonly)
- [Microsoft Azure](https://azure.microsoft.com)
- [GitHub Actions](https://github.com/features/actions)
- [OpenWrt](https://github.com/openwrt/openwrt)
- [tmate](https://github.com/tmate-io/tmate)
- [mxschmitt/action-tmate](https://github.com/mxschmitt/action-tmate)
- [csexton/debugger-action](https://github.com/csexton/debugger-action)
- [Cowtransfer](https://cowtransfer.com)
- [WeTransfer](https://wetransfer.com/)
- [Mikubill/transfer](https://github.com/Mikubill/transfer)
- [softprops/action-gh-release](https://github.com/softprops/action-gh-release)
- [ActionsRML/delete-workflow-runs](https://github.com/ActionsRML/delete-workflow-runs)
- [dev-drprasad/delete-older-releases](https://github.com/dev-drprasad/delete-older-releases)
- [peter-evans/repository-dispatch](https://github.com/peter-evans/repository-dispatch)

## License

[MIT](https://github.com/P3TERX/Actions-OpenWrt/blob/main/LICENSE) © [**P3TERX**](https://p3terx.com)
