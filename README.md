# 序章隐藏方案 · 公开参考架构 (Xuzhang Hide Open)

> 面向 Android Root 环境（KernelSU 系列 / Magisk 系列 / APatch 系列）的分层隐藏参考方案、基础部署脚手架与配置模板。

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Android](https://img.shields.io/badge/Android-10%2B%20(API%2029%2B)-green.svg)]()

---

## 项目说明

本仓库公开**序章公开版隐藏方案**的整体分层设计思路、多 Root 管理器适配原则、基础环境探测脚本以及精简配置模板，供 Android 玩机与环境研究社区参考学习。

> **开源边界说明（请先阅读）**：
> 为避免配置被滥用及兼顾不同机型/内核的差异性，本仓库**仅包含公开架构说明、通用脚手架与占位示例配置**，以下内容**未内置**，需开发者结合自身设备自行补全或调优：
> - 各类定制编译模块与二进制 `.zip` 安装包（请前往各上游开源项目获取）；
> - 针对特定检测环境深度调优的精确参数组合与完整预设列表（如应用隐藏完整模板、Zygisk 挂载隔离精细参数、内核级特性参数等）；
> - 细粒度外置存储/系统残留特征库、UID 规则生成逻辑、Keybox 上游同步源及自动化守护脚本。

---

## 分层隐藏架构总览

本方案采用**五层解耦设计**，避免单一模块承担过多职责导致不同管理器间冲突：

```mermaid
flowchart TD
    L1["Layer 1 · 内核与 Root 管理器层\n(KernelSU / SukiSU / KSU Next / Magisk / APatch)"] --> L2
    L2["Layer 2 · Zygisk 挂载隔离层\n(外置 Zygisk 引擎 · 统一白名单/卸载策略)"] --> L3
    L3["Layer 3 · 应用列表隔离层\n(HMA-OSS 类模块 · 按作用域隔离敏感包名)"] --> L4
    L4["Layer 4 · 硬件认证与属性伪装层\n(Keymint / Attestation 类模块 · VerifiedBoot 状态一致性)"] --> L5
    L5["Layer 5 · 存储与运行环境卫生层\n(FUSE 路径隔离 · 临时文件与第三方残留清理)"]
```

详细原理见 [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)。

---

## 支持的公开适配路线

| 路线 | 适用 Root 管理器 | 核心特点 | 详细说明 |
| :--- | :--- | :--- | :--- |
| **方案一：KSU 解锁通用** | KernelSU / SukiSU Ultra / KSU Next / ReSukiSU / RKSU / MKSU | 已解锁 Bootloader 的标准五层组合方案 | [docs/SCHEMES.md#方案一](docs/SCHEMES.md) |
| **方案二：KSU 免解精简** | KernelSU 系列（原厂 BL 锁定环境） | 保留原生锁状态，精简硬件认证层模块 | [docs/SCHEMES.md#方案二](docs/SCHEMES.md) |
| **方案三：Magisk 系适配** | Magisk / Magisk Alpha / Kitsune Mask | 关闭内置 Zygisk，统一交由外置 Zygisk 管理 | [docs/SCHEMES.md#方案三](docs/SCHEMES.md) |
| **方案四：APatch 系适配** | APatch / FolkPatch | 需先完成 AndroidPatch 系统修补再通过 `apd` 部署 | [docs/SCHEMES.md#方案四](docs/SCHEMES.md) |

---

## 推荐上游开源组件职责参考

本仓库不分发任何第三方二进制包，部署前请自行从各上游项目获取适配版本：

| 层级 | 模块职责 | 常见上游方向 | 备注 |
| :--- | :--- | :--- | :--- |
| Zygisk 引擎 | 统一提供外置 Zygisk 与挂载命名空间隔离 | Zygisk Next 等外置实现 | Magisk / APatch 需关闭内置 Zygisk 避免冲突 |
| 应用列表隐藏 | 按黑白名单隔离敏感管理应用与模块包名 | HMA-OSS (Zygisk) | 需结合自身安装环境配置过滤模板 |
| 证书与属性层 | 维护 VerifiedBoot / Keymint 认证一致性 | Keymint / TrickyStore 类实现 | 原生未解锁（免解）环境通常无需安装 |
| 存储路径隐藏 | 减少外置存储及 FUSE 侧信道特征暴露 | FuseHide 类实现 | 需配合定期清理临时目录 |

---

## 仓库目录结构

```text
xuzhang-hide-open/
├── README.md                          # 项目总览与使用说明
├── LICENSE                            # MIT 开源协议
├── docs/
│   ├── ARCHITECTURE.md                # 五层隐藏架构与解耦原则
│   └── SCHEMES.md                     # KSU / Magisk / APatch 四类公开适配路线
├── scripts/
│   ├── probe_env.sh                   # 基础设备与 Root 管理器探测脚本
│   ├── install_modules.sh             # 多管理器通用本地模块顺序刷入脚手架
│   └── health_check.template.sh       # 模块与环境状态基础体检模板（可扩展）
└── configs/
    ├── zygisk.conf.example            # Zygisk 策略参数占位模板
    ├── hma_preset.example.json        # HMA 应用列表隔离配置结构示例
    ├── keybox.example.xml             # Android Attestation Keybox 结构占位示例
    └── selinux_feature.example        # KSU 内核特性配置占位示例
```

---

## 快速使用（脚手架参考）

1. **探测当前设备与 Root 管理器**：
   ```bash
   su -c "sh scripts/probe_env.sh"
   ```
2. **准备上游模块包**：
   将你自行获取并校验过 SHA-256 的模块 `.zip` 按刷入顺序编号放入 `modules/` 目录（如 `01-*.zip`、`02-*.zip`）。
3. **顺序刷入模块**：
   ```bash
   su -c "sh scripts/install_modules.sh ./modules"
   ```
4. **补充自定义配置与重启**：
   参考 `configs/*.example` 补全你的本地配置参数，冷重启设备后运行基础体检模板：
   ```bash
   su -c "sh scripts/health_check.template.sh"
   ```

---

## 免责声明

- 本项目仅供 Android 系统安全研究、内核机制学习与个人设备环境管理参考，请勿用于任何违反法律法规或服务条款的用途。
- 修改系统模块与 Root 配置存在一定风险，操作前请做好重要数据备份并熟悉救砖流程。
