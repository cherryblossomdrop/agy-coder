# Agy Coder (`agy-coder`)

[English](README.en.md) | 简体中文

面向 **Antigravity** 的纯语言无关「**主智能体 Orchestrator + 隔离 `coder` 子代理**」编排插件。

`agy-coder` 聚焦于解决多代理协作中最核心的两个工程问题：**上下文隔离防污染**与**职责边界解耦**。它不包含任何框架/语言专属规则，而是通过施工单的「外部规范路径插槽」与您自己的 `~/.gemini/GEMINI.md`、`~/.gemini/rules/` 或项目级 `AGENTS.md` 正交协同工作。

---

## 核心设计理念

- **职责正交隔离**：
  - **主智能体（Orchestrator）**：聚焦需求消歧、只读探索代码与根因定位、架构拆解、签发施工单、只读审查 `git diff` 零信任验收与用户沟通；严禁亲自写业务代码或陷入编译排错循环。
  - **`coder` 子代理**：在独立上下文窗口中专职执行代码修改、编译排错与单元测试。
- **双向防污染机制**：
  - `agents/coder.md` 强制开启 `inheritCustomizations: false` 与 `inheritMcp: false`，实现引擎级纯净冷启动。
  - 下行仅传递精简施工单与规范路径索引（不贴聊天历史与规范原文）；上行把长文件全文与编译刷屏日志消化在子会话内，只回传修改路径、验证结果与风险摘要。
- **可插拔外部规范槽位**：您的 Flutter、Android、UI 或团队规范继续保留在 `~/.gemini/GEMINI.md`、`~/.gemini/rules/*.md` 或项目 `AGENTS.md` 中；主智能体按需命中后仅把路径填入施工单，由 `coder` 按需读取，零 Turn-0 税、零框架绑定。
- **并行写锁与二振出局熔断**：支持多模块并行派发多个 `coder`（强制可写文件集 100% 互不重叠），同一错误连续修复 2 次未果立即停手上报。
- **防路由劫持**：即便环境同时安装 `dart-coder` / `dart-reviewer` 等其他插件代理，所有实现任务统一锁定派发给 `coder` 并仅使用其原生工具。

---

## 安装方式（任选其一）

### 方式一：终端一键安装（推荐）

安装脚本仅在检测到冲突的独立 `~/.gemini/config/agents/coder.md` 时将其备份到 `~/.gemini/backup-pre-plugin/` 后移除；**绝不触碰**您的 `~/.gemini/GEMINI.md`、`~/.gemini/rules/` 或 `config.json`。

- **Windows (PowerShell)**：

```powershell
irm https://raw.githubusercontent.com/cherryblossomdrop/agy-coder/main/install.ps1 | iex
```

- **macOS / Linux / WSL**：

```sh
curl -fsSL https://raw.githubusercontent.com/cherryblossomdrop/agy-coder/main/install.sh | sh
```

> 若需保留旧版独立的 `~/.gemini/config/agents/coder.md`，可在运行前设置 `AGY_KEEP_LOOSE=1`。

### 方式二：直接发给 Antigravity 智能体安装

```text
请帮我安装 agy-coder 插件：
1. 根据当前操作系统执行一键安装脚本（Windows PowerShell 运行 `irm https://raw.githubusercontent.com/cherryblossomdrop/agy-coder/main/install.ps1 | iex`，macOS/Linux 运行 `curl -fsSL https://raw.githubusercontent.com/cherryblossomdrop/agy-coder/main/install.sh | sh`）。
2. 运行 `agy plugin validate ~/.gemini/config/plugins/agy-coder --strict` 与 `agy plugin list --json` 确认 `agy-coder` 已启用且包含 `coder` 子代理、`AGENTS.md` 规则与 `agy-coder` 技能。
```

### 方式三：Git 克隆 + 原生 CLI 安装

```sh
git clone https://github.com/cherryblossomdrop/agy-coder.git
agy plugin install ./agy-coder
```

---

## 插件结构

```text
agy-coder/
├── plugin.json                 # Antigravity 插件清单
├── assets/logo.svg             # 128x128 矢量图标
├── agents/coder.md             # 上下文隔离的 coder 子代理（inheritMcp/Customizations: false）
├── rules/AGENTS.md             # 纯编排调度协议、施工单契约与跨语言通用编码铁律
├── skills/agy-coder/SKILL.md   # 健康检查与冲突检测技能
├── install.ps1 / install.sh    # 跨平台一键安装脚本
└── uninstall.ps1 / uninstall.sh
```

---

## 升级与卸载

- **升级**：重新执行上方对应平台的一键安装命令即可覆盖更新。
- **卸载**：
  - **Windows (PowerShell)**：`irm https://raw.githubusercontent.com/cherryblossomdrop/agy-coder/main/uninstall.ps1 | iex`（或本地 `.\uninstall.ps1`）
  - **macOS / Linux / WSL**：`curl -fsSL https://raw.githubusercontent.com/cherryblossomdrop/agy-coder/main/uninstall.sh | sh`（或本地 `sh ./uninstall.sh`）

> 卸载仅移除 `~/.gemini/config/plugins/agy-coder`，不会修改 `config.json`、`~/.gemini/GEMINI.md` 或 `~/.gemini/rules/`。

---

## 开源协议

基于 [MIT License](LICENSE) 开源。
