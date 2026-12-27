# RTL9617C 天邑光猫固件云编译

基于 [crysister/rtl9617c-immortalwrt](https://github.com/crysister/rtl9617c-immortalwrt)（`master` 分支）源码，用 GitHub Actions 云端编译 **ImmortalWrt（Linux 6.18）** 固件。**不存放源码**，每次从上游拉取；靠缓存工具链和 `dl` 加速。

## 支持的机型

| 机型 | Profile | 网口 | 说明 |
|------|---------|------|------|
| 天邑 TYFZA1 2.5G | `tianyi_tyfza1_2p5g` | 2.5G | 标准版 |
| 天邑 TYFZA1 4GE | `tianyi_tyfza1_4ge` | 4GE | 标准版 |
| 天邑 TYFZA1 2.5G ASIC | `tianyi_tyfza1_2p5g_asic` | 2.5G | ASIC 版 |
| 天邑 TYFZA1 4GE ASIC | `tianyi_tyfza1_4ge_asic` | 4GE | ASIC 版 |

> 这 4 个机型是 crysister 源码独有的（lyq1996 主仓库没有）。ASIC 版和标准版 DTS 不同，**固件不通用**，请勿刷错。

## 内置功能（纯净路由版）

- **路由基础**：WAN（lan1 2.5G / 4GE）/ LAN 桥、防火墙 + NAT、DHCP、Wi-Fi 6（WFO 硬件卸载）、组播代理（omcproxy）
- **RTL9617C 专属**：PE 协处理器看板、智能硬件流控 v2（首包 DPI 七层识别 + 8 队列硬件 QoS）
- **USB 挂载**：block-mount + kmod-usb-storage / uas + VFAT / exFAT / NTFS3 / ext4（原版内核没有这些文件系统模块，插 U 盘只能识别不能挂）
- **主题/调频**：Argon 主题、autocore（概览页 CPU 频率 + 温度）、原生 rtl9617c-cpu（CPU Frequency 页面 + init；文件从 luci-app-rtl9617c-pon 提取到 files/，仍用 system.cpu.* 配置）。不再用 luci-app-cpufreq
- **rtl9617c-toys 小挂件**：客户端统计（client-stats）
- **DPI 引擎编译时二选一**（workflow 输入 `dpi_mode`）：`qos` = rtl9617c 智能硬件流控 v2 + 首包七层 DPI + L3FE 硬件分载；`oaf` = OpenAppFilter 家长控制（服务 → 应用过滤）。两者互斥，按 `configs/dpi-<mode>.config` 只编一套，**默认 qos**。没有运行时切换脚本/页面
- **管理与统计**：luci-app-ttyd（网页终端）、luci-app-nlbwmon（每客户端流量统计）、luci-app-statistics（collectd 图表；含温度 thermal / 调频 cpufreq / 磁盘 df）
- **USB / NAS**：luci-app-diskman（磁盘分区/格式化 UI）、luci-app-ksmbd + ksmbd-server（SMB 共享）、luci-app-aria2 / luci-app-transmission（下载）
- **已移除**：SSR Plus / OpenClash 及全套代理核心、QModem、ddns-go / ddnsto、FXS 电话、FTTR、**PON/ONU 相关**（luci-app-rtl9617c-pon + rtl9617c-pon-control，后者由 patches/ 的 image/Makefile 去掉）、状态页温度行（status-temp，依赖 PON 包）、PON 桥接助手（pon-bridge）

> DPI 配置默认值（`files/etc/uci-defaults/92-rtl9617c-dpi-tuning`，仅 qos 模式生效）：`dpi.dpi_max_pkts` 16→32（首包检查窗口 ×2）、`global.default_cos` 0→2（未分类流量从 Q0 改到 Q2 默认/普通）。不改 DPI 软件，不打包签名库（签名仍手动导入）。
> 选 `oaf` 固件时：OAF 需要能看见流量，**不要开 firewall 的 flow_offloading / flow_offloading_hw**（OAF 页面里的 disable_hnat 也会帮你关）；选 `qos` 时可以在 防火墙 → 路由/NAT 卸载 里开硬件分载。
>
> 温度：概览页的 CPU 行已由 autocore 显示（例：`ARMv8 ... x 4 (1000MHz, 62.2°C)`）；原 rtl9617c-cpu 页面顶部也有温度 KPI；也可 `cat /sys/class/thermal/thermal_zone0/temp`。不需要 status-temp 小挂件。
>
> 需要代理时请自行在固件里安装 sing-box / OpenClash 等（自备运行文件），本固件不预置任何代理插件。

## 怎么编译

1. 打开本仓库 **Actions** → 左侧选 **Build RTL9617C 天邑固件**。
2. 点 **Run workflow**：
   - `device`：选 `all` 一次编全部 4 款，或单独选一个机型；
   - `ignore_cache`：默认 `false`（用缓存加速），想强制全量重编选 `true`；
   - `upload_release`：默认 `true`，产物发到 Release；
   - `dpi_mode`：**二选一**：`qos`（默认）＝ rtl9617c 智能硬件流控 v2 + DPI + 硬件分载；`oaf` ＝ OpenAppFilter 家长控制（不带 qos-v2）。同一固件只编其中一套 DPI。
3. 跑完后到 **Releases** 下载对应机型的固件，或在本次 Actions 页面底部下载 Artifacts。

**Release 版本规则**：每次编译生成一条**独立 Release**（tag 带时间戳，如 `rtl9617c-tianyi-tyfza1-2p5g-20261207-1745`）。最新那条标记为**正式版**（醒目、带 Latest 标记），之前的历史版本自动转为**预发布**保留（灰色标记，仍可下载用于回退）。认准没有 "Pre-release" 标签的那条就是最新固件。

另外：每周日 18:00（UTC+8）自动全量编一次；修改 `configs/`、`scripts/` 或 workflow 也会触发。

## 缓存机制（为什么这样更快）

- **工具链缓存**：`staging_dir/host*` 和 `staging_dir/tool*`，按「源码+分支+commit」做 key，首次编译后存缓存，后续命中直接跳过工具链（省 20–40 分钟）。
- **ccache**：缓存 C/C++ 编译中间产物。
- **dl 缓存**：缓存下载的源码包，避免重复下载。
- **matrix 并行**：4 个机型同时编，总时长接近单个机型。

命中缓存后单次编译约 10–20 分钟，首次全量约 1 小时。

## 目录结构

```
.github/workflows/build.yml   # 主编译流程（matrix 4 机型 + 缓存 + Release）
scripts/prepare-config.sh      # 拼接 .config，只保留一个机型 profile
scripts/defconfig.sh           # defconfig 并校验机型唯一
scripts/diy-part1.sh           # 纯净版：不再拉取 SSR Plus/OpenClash/QModem，仅保留 rust 构建修复
scripts/diy-part2.sh           # 时区/5G WiFi/版本标记定制
configs/common.config          # 通用配置
configs/<profile>.config       # 各机型配置
configs/ucode/mac80211.uc      # 无线生成器（SSID 按机型固化）
```

## 已固化修复（无开机脚本）

- **全部机型**：默认 Wi-Fi SSID 按机型命名（`TYFZA1-2.5G_2.4G`/`_5G`、`TYFZA1-4GE-ASIC_5G` 等），国家码 CN；编译期固化 `mac80211.uc` 实现，无开机脚本。
- 天邑未固化 `/etc/config/system`，`01_leds` 正常生成网口灯 trigger，无网口灯缺失问题。

## 刷机提醒

- 第三方固件有变砖风险，刷机前**务必备份原厂 mtd 分区**。
- 可配合 [rtl9617c-uboot](https://github.com/lyq1996/rtl9617c-uboot)（带 Web 恢复页）救砖——注意确认 U-Boot 是否支持你的具体机型。
- 确认好自己的硬件版本再刷，ASIC 版与标准版固件不通用。
