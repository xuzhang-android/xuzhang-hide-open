# 多管理器公开适配路线说明

本文档列出四类公开适配路线的高层部署步骤与前置注意事项。具体调优参数、私有配置模板及精细修复脚本未在公开仓库中写死，请结合目标设备自行补齐。

---

## 方案一：KSU 系列（已解锁通用）

- **适用环境**：KernelSU / SukiSU Ultra / KSU Next / ReSukiSU / FinaSU / RKSU / MKSU（Bootloader 已解锁）。
- **安装器**：`ksud module install <module.zip>`
- **建议部署顺序**：
  1. **前置检查**：确认 `ksud` 可正常调用；若内核支持额外隐藏特性，可按内核文档单独开启（参考 [../configs/selinux_feature.example](../configs/selinux_feature.example)）。
  2. **刷入 Zygisk 引擎**：安装外置 Zygisk 模块并预置基础策略参数（参考 [../configs/zygisk.conf.example](../configs/zygisk.conf.example)）。
  3. **刷入应用列表隐藏模块**：如 HMA-OSS Zygisk，并导入你自行维护的包名过滤规则。
  4. **刷入硬件认证层模块**：如 Keymint / Attestation 类模块，按模块文档配置有效证书链与目标包列表。
  5. **刷入存储隔离模块**：如 FuseHide 类模块。
  6. **收尾清理与重启**：清理 `/data/local/tmp` 中的临时安装文件并执行冷重启。

---

## 方案二：KSU 系列（免解 / 原厂 BL 锁定）

- **适用环境**：未解锁 Bootloader 的 KSU 内核环境（原生 `verifiedbootstate=green` 且设备锁为 `locked`）。
- **核心原则**：
  - **不要**强行刷入改写 Keymint / Keybox 的认证伪装模块，保留设备原厂硬件证书状态；
  - 仅保留 **Zygisk 隔离层 + 应用列表隐藏层 + 存储路径隐藏层** 三个核心层次；
  - 具体内核特性参数与特殊机型兼容项需按实际 ROM 自行验证。

---

## 方案三：Magisk / Magisk Alpha / Kitsune Mask

- **适用环境**：标准 Magisk、Magisk Alpha 或 Kitsune Mask。
- **安装器**：`magisk --install-module <module.zip>`
- **前置注意事项**：
  1. **必须关闭管理器内置 Zygisk 与内置排除列表强执**，避免与外置 Zygisk 引擎发生双重 Hook 冲突；
  2. 执行自动化脚本时优先使用全局挂载命名空间（如 `su --mount-master`）；
  3. 其余模块层次与方案一保持一致，具体外置 Zygisk 挂载策略数值需按 Magisk 版本自行测试调优。

---

## 方案四：APatch / FolkPatch

- **适用环境**：APatch / FolkPatch。
- **安装器**：`apd module install <module.zip>`
- **前置注意事项**：
  1. 部署前必须确认管理器首页已完成 **AndroidPatch（系统修补）** 且 `/data/adb/apd` 存在可执行；
  2. 若管理器内置了实验性 Zygisk 选项，建议先关闭再刷入统一的外置 Zygisk 模块；
  3. 其余模块层次与方案一保持一致，安装完成后冷重启生效。
