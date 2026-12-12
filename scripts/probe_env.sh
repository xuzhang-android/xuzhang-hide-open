#!/system/bin/sh
# 序章隐藏方案 · 公开基础环境探测脚本
# 用法: su -c "sh scripts/probe_env.sh"

set -u

MODEL="$(getprop ro.product.model 2>/dev/null || true)"
REL="$(getprop ro.build.version.release 2>/dev/null || true)"
SDK="$(getprop ro.build.version.sdk 2>/dev/null || true)"
ABI="$(getprop ro.product.cpu.abi 2>/dev/null || true)"
KVER="$(uname -r 2>/dev/null || true)"
SELINUX_MODE="$(getenforce 2>/dev/null || echo Unknown)"

# 探测 KSU 系列安装器
KSUD=""
for p in /data/adb/ksud /data/adb/ksu/bin/ksud /system/bin/ksud; do
  if [ -x "$p" ]; then
    KSUD="$p"
    break
  fi
done
[ -z "$KSUD" ] && KSUD="$(command -v ksud 2>/dev/null || true)"

# 探测 Magisk 系列安装器
MAGISK_BIN=""
for p in /debug_ramdisk/magisk /sbin/magisk /system/bin/magisk /data/adb/magisk/magisk; do
  if [ -x "$p" ]; then
    MAGISK_BIN="$p"
    break
  fi
done
[ -z "$MAGISK_BIN" ] && MAGISK_BIN="$(command -v magisk 2>/dev/null || true)"

# 探测 APatch 系列安装器
APD_BIN=""
for p in /data/adb/apd /data/adb/ap/bin/apd; do
  if [ -x "$p" ]; then
    APD_BIN="$p"
    break
  fi
done
[ -z "$APD_BIN" ] && APD_BIN="$(command -v apd 2>/dev/null || true)"

VB_STATE="$(getprop ro.boot.verifiedbootstate 2>/dev/null || true)"
DEV_LOCK="$(getprop ro.boot.vbmeta.device_state 2>/dev/null || true)"

echo "=== Device Environment ==="
echo "MODEL=${MODEL}"
echo "ANDROID=${REL} (SDK ${SDK})"
echo "ABI=${ABI}"
echo "KERNEL=${KVER}"
echo "SELINUX=${SELINUX_MODE}"
echo "VERIFIED_BOOT=${VB_STATE:-unknown}"
echo "VBMETA_LOCK=${DEV_LOCK:-unknown}"
echo ""
echo "=== Detected Root Managers ==="
if [ -n "$KSUD" ]; then
  echo "KSU=1 (${KSUD})"
else
  echo "KSU=0"
fi
if [ -n "$MAGISK_BIN" ]; then
  echo "MAGISK=1 (${MAGISK_BIN})"
else
  echo "MAGISK=0"
fi
if [ -n "$APD_BIN" ]; then
  echo "APATCH=1 (${APD_BIN})"
else
  echo "APATCH=0"
fi
