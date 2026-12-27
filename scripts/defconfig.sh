#!/usr/bin/env bash
# Run make defconfig once, then verify target/subtarget/profile selection
# and the pure-router feature set.
set -euo pipefail

SRC="${1:-$(pwd)}"
cd "$SRC"

make defconfig

grep -q '^CONFIG_TARGET_taurus=y' .config || {
  echo "::error::目标平台未选中 CONFIG_TARGET_taurus"; exit 1; }
grep -q '^CONFIG_TARGET_taurus_generic=y' .config || {
  echo "::error::Subtarget 未选中 CONFIG_TARGET_taurus_generic"; exit 1; }

N=$(grep -c '^CONFIG_TARGET_taurus_generic_DEVICE_.*=y' .config || true)
if [ "$N" -ne 1 ]; then
  echo "::error::应只选中 1 个机型，实际 $N 个"
  grep '^CONFIG_TARGET_taurus_generic_DEVICE_' .config || true
  exit 1
fi

echo "配置校验通过: $(grep '^CONFIG_TARGET_taurus_generic_DEVICE_.*=y' .config)"

# ---- 纯净版必需包：路由基础 + QoS/DPI + USB 挂载 + Argon + CPU 调频 ----
REQUIRED=(
  luci-app-firewall
  luci-app-rtl9617c-qos-v2
  luci-app-appfilter
  appfilter
  luci-app-rtl9617c-pe
  luci-app-rtl9617c-client-stats
  luci-theme-argon
  autocore
  luci-app-ttyd
  ttyd
  luci-app-nlbwmon
  nlbwmon
  luci-app-statistics
  luci-app-diskman
  luci-app-ksmbd
  ksmbd-server
  luci-app-aria2
  luci-app-transmission
  block-mount
  kmod-usb-storage
  kmod-usb-storage-uas
  kmod-fs-vfat
  kmod-fs-exfat
  kmod-fs-ntfs3
  kmod-fs-ext4
)
MISSING=""
for p in "${REQUIRED[@]}"; do
  grep -q "^CONFIG_PACKAGE_${p}=y" .config || MISSING="${MISSING} ${p}"
done
if [ -n "$MISSING" ]; then
  echo "::warning::以下纯净版必需包未在最终 .config 中生效:${MISSING}"
else
  echo "纯净版必需包校验通过（${#REQUIRED[@]} 项）"
fi

# QoS v2 的 DPI 引擎
grep -q '^CONFIG_PACKAGE_luci-app-rtl9617c-qos-v2_WITH_DPI=y' .config || \
  echo "::warning::QoS DPI 引擎未启用"

# 简体中文：luci i18n 包是 HIDDEN，必须靠 LUCI_LANG_zh_Hans 拉入
grep -q '^CONFIG_LUCI_LANG_zh_Hans=y' .config || \
  echo "::warning::简体中文语言未启用"
grep -q 'luci-i18n-base-zh-cn' .config && \
  echo "简体中文语言包校验通过：base-zh-cn 已在 .config" || \
  echo "::warning::luci-i18n-base-zh-cn 未进入 .config"

# ---- 纯净版不应出现的包（若被迫进入会告警） ----
FORBIDDEN=(
  luci-app-ssr-plus
  luci-app-openclash
  xray-core
  mihomo
  luci-app-qmodem-next
  qmodem
  luci-app-ddns-go
  luci-app-ddnsto
  ddnsto
  luci-app-rtl9617c-fxs
  luci-app-fttr
  luci-app-rtl9617c-pon
  rtl9617c-pon-control
  luci-app-rtl9617c-status-temp
  luci-app-rtl9617c-pon-bridge
)
LEFT=""
for p in "${FORBIDDEN[@]}"; do
  grep -q "^CONFIG_PACKAGE_${p}=y" .config || continue
  LEFT="${LEFT} ${p}"
done
if [ -n "$LEFT" ]; then
  echo "::warning::纯净版仍选中了以下应移除的包:${LEFT}"
else
  echo "纯净版无代理 / 模组 / DDNS / 电话 / FTTR / PON 等附加包"
fi
