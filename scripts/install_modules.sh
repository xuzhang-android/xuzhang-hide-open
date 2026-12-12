#!/system/bin/sh
# 序章隐藏方案 · 多管理器通用本地模块顺序刷入脚手架
# 用法: su -c "sh scripts/install_modules.sh ./modules"
# 说明:
#   1. 本脚本仅演示通用的顺序刷入流程，不含任何内置二进制模块；
#   2. 请将自行从上游开源项目获取的 .zip 模块按序号（如 01-*.zip）放入目标目录；
#   3. 进阶前置调优、模块冲突清理及安装后配置同步请按自身设备需求扩展。

set -u

MOD_DIR="${1:-./modules}"

if [ "$(id -u)" != "0" ]; then
  echo "[ERR] 请使用 Root 权限运行本脚本。"
  exit 1
fi

if [ ! -d "$MOD_DIR" ]; then
  echo "[ERR] 模块目录不存在: $MOD_DIR"
  echo "      请先创建该目录并放入按顺序编号的模块 .zip 文件。"
  exit 1
fi

# 自动识别当前可用安装器（优先级: KSU -> APatch -> Magisk）
INSTALLER_TYPE=""
INSTALLER_BIN=""

for p in /data/adb/ksud /data/adb/ksu/bin/ksud; do
  if [ -x "$p" ]; then
    INSTALLER_TYPE="ksu"
    INSTALLER_BIN="$p"
    break
  fi
done

if [ -z "$INSTALLER_TYPE" ] && [ -x /data/adb/apd ]; then
  INSTALLER_TYPE="apatch"
  INSTALLER_BIN="/data/adb/apd"
fi

if [ -z "$INSTALLER_TYPE" ]; then
  MB="$(command -v magisk 2>/dev/null || true)"
  if [ -n "$MB" ]; then
    INSTALLER_TYPE="magisk"
    INSTALLER_BIN="$MB"
  fi
fi

if [ -z "$INSTALLER_TYPE" ]; then
  echo "[ERR] 未识别到受支持的 Root 管理器安装器 (ksud / apd / magisk)。"
  exit 1
fi

echo "[INFO] 检测到安装器: ${INSTALLER_TYPE} (${INSTALLER_BIN})"

# TODO: 如需在刷入前执行自定义环境预处理（如关闭内置 Zygisk / 配置内核特性），请在此处补充。

COUNT=0
for zipf in "$MOD_DIR"/*.zip; do
  [ -f "$zipf" ] || continue
  COUNT=$((COUNT + 1))
  echo "----------------------------------------"
  echo "[INFO] (${COUNT}) 正在刷入: $(basename "$zipf")"

  case "$INSTALLER_TYPE" in
    ksu|apatch)
      "$INSTALLER_BIN" module install "$zipf" </dev/null
      rc=$?
      ;;
    magisk)
      "$INSTALLER_BIN" --install-module "$zipf" </dev/null
      rc=$?
      ;;
    *)
      rc=1
      ;;
  esac

  if [ "$rc" -ne 0 ]; then
    echo "[ERR] 刷入失败 (exit=${rc}): $(basename "$zipf")"
    exit "$rc"
  fi
  echo "[OK] 刷入成功: $(basename "$zipf")"
done

if [ "$COUNT" -eq 0 ]; then
  echo "[WARN] 目录中未找到任何 .zip 模块文件: $MOD_DIR"
  exit 1
fi

# TODO: 在此处补充安装后的自定义参数同步与临时目录清理逻辑。
echo "----------------------------------------"
echo "[OK] 共完成 ${COUNT} 个模块的顺序刷入，请冷重启设备使模块生效。"
