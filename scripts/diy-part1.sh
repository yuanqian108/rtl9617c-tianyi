#!/bin/bash
# ================================================
# diy-part1.sh —— 纯净路由版：不再拉取任何第三方插件源码
#
# 原版这里会 clone：
#   - luci-app-openclash（OpenClash 界面）
#   - fw876/helloworld（SSR Plus 及 xray/mihomo/ss-redir/... 全套核心）
#   - FUjr/QModem（4G 模组管理）
# 纯净固件不需要这些，整套已移除。
# 但 rust 的宿主构建修复仍需保留：openwrt-fttr（2.5G Cane FPGA 驱动）
# 是 Rust 程序，需要构建 rust 工具链。
# ================================================

set -euo pipefail

echo "diy-part1.sh：纯净路由版，跳过第三方插件拉取"

# ---- rust host 构建修复 ----
# ImmortalWrt packages feed 的 rust 1.96.1 Makefile 使用
# --set=llvm.download-ci-llvm=true，会从 ci-artifacts.rust-lang.org 下载
# 预编译 LLVM；该 commit 的 CI 产物已被清理，返回 404 导致编译失败。
# OpenWrt 官方已改为 false（本地从源码构建 LLVM），这里同步该修复。
RUST_MK="feeds/packages/lang/rust/Makefile"
if [ -f "$RUST_MK" ]; then
  if grep -q 'llvm.download-ci-llvm=true' "$RUST_MK"; then
    sed -i 's/llvm\.download-ci-llvm=true/llvm.download-ci-llvm=false/' "$RUST_MK"
    echo "✅ rust Makefile 已修正：download-ci-llvm=true -> false（避免 CI 产物 404）"
  else
    echo "rust Makefile 无需修正（已是 false 或字段不存在）"
  fi
else
  echo "::warning::未找到 $RUST_MK，跳过 rust 修复"
fi

echo "diy-part1.sh 完成（纯净路由版）"
