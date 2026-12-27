#!/bin/bash
# ================================================
# diy-part1.sh —— 纯净路由版：不再拉取任何第三方插件源码
#
# 原版这里会 clone：
#   - luci-app-openclash（OpenClash 界面）
#   - fw876/helloworld（SSR Plus 及 xray/mihomo/ss-redir/... 全套核心）
#   - FUjr/QModem（4G 模组管理）
# 纯净固件不需要这些，整套已移除；本脚本保留为空操作，workflow 无需改动。
# ================================================

set -euo pipefail

echo "diy-part1.sh：纯净路由版，无第三方插件需要拉取"
exit 0
