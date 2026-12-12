#!/system/bin/sh
# 序章隐藏方案 · 公开版基础环境体检模板
# 用法: su -c "sh scripts/health_check.template.sh"
# 说明:
#   本脚本仅提供基础结构检查示例，细粒度参数校验、残留特征库与密钥吊销核验请按需自行扩展。

set -u

PASS=0
TOTAL=4

echo "=== Xuzhang Hide Open · 基础环境体检 ==="

# 1. SELinux 运行模式检查
ENF="$(getenforce 2>/dev/null || echo Unknown)"
if [ "$ENF" = "Enforcing" ]; then
  echo "[OK]   1. SELinux 状态: Enforcing"
  PASS=$((PASS + 1))
else
  echo "[WARN] 1. SELinux 状态异常: ${ENF} (建议保持 Enforcing)"
fi

# 2. 外置 Zygisk 模块存在性检查（精细参数校验请自行补充）
if [ -d /data/adb/modules/zygisksu ] && [ ! -f /data/adb/modules/zygisksu/disable ]; then
  echo "[OK]   2. 外置 Zygisk 模块: 已安装且启用"
  PASS=$((PASS + 1))
else
  echo "[WARN] 2. 外置 Zygisk 模块: 未检测到或未启用"
fi

# 3. 应用列表隐藏配置文件检查（模板内容完整性请自行校验）
HMA_FOUND=0
for d in /data/misc/hide_my_applist* /data/system/hide_my_applist*; do
  if [ -f "$d/config.json" ]; then
    HMA_FOUND=1
    break
  fi
done
if [ "$HMA_FOUND" -eq 1 ]; then
  echo "[OK]   3. HMA 配置文件: 已存在"
  PASS=$((PASS + 1))
else
  echo "[WARN] 3. HMA 配置文件: 尚未初始化"
fi

# 4. 启动属性一致性基础检查
VB="$(getprop ro.boot.verifiedbootstate 2>/dev/null || echo unknown)"
LOCK="$(getprop ro.boot.vbmeta.device_state 2>/dev/null || echo unknown)"
if [ "$VB" = "green" ] && [ "$LOCK" = "locked" ]; then
  echo "[OK]   4. 启动状态属性: verifiedboot=${VB}, device_state=${LOCK}"
  PASS=$((PASS + 1))
else
  echo "[WARN] 4. 启动状态属性: verifiedboot=${VB}, device_state=${LOCK}"
fi

# TODO: 可在此继续扩展自定义检查项：
#   - 内核隐藏特性状态校验
#   - 硬件认证守护进程与证书有效性校验
#   - 高版本 Android 作用域/UID 规则校验
#   - 外置存储与临时目录残留扫描

echo "========================================"
echo "基础体检得分: ${PASS} / ${TOTAL}"
