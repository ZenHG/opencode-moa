# THIRD-PARTY-NOTICES

本仓库为 **MoA 配置包**：不含业务代码，只含 agent 定义、配置、安装脚本、测试与文档。以下为运行时依赖与来源边界。

## 一、运行时宿主：OpenCode（上游项目）

- 本包是 OpenCode 的配置/agent 定义集合，**不包含 OpenCode 本体代码**，也不修改其源码。
- 配置语义以官方文档为准：<https://opencode.ai/docs/>

## 二、模型与权重：均**未**随包分发

- 所有 agent 通过 `opencode-go/<model>` 引用远端模型，凭据由用户自行配置。
- 本包不分发任何模型权重、数据集或微调产物。

## 三、思路来源（无代码复制）

- MoA（Mixture-of-Agents）、多智能体辩论/验证的公开研究与工程实践，仅作为设计参考，未复制任何实现代码。
- 具体出处的标注见 `docs/superpowers/specs/` 下的设计文档「出处与反证」节。

## 四、本包依赖（均为外部工具，不随包分发）

| 依赖 | 用途 | 许可 |
|---|---|---|
| PowerShell 7+ (`pwsh`) | 安装脚本与全部测试 | MIT |
| Node.js (>=14) | `longloop/server.js`（状态控制面 MCP） | MIT |
| jq | `install.sh` 合并配置（可选，脚本可自动安装） | MIT |
| Git | 版本控制与发布 | GPL-2.0 |
| OpenCode CLI v2 | 驱动 agent 会话 | 见上游 |

## 五、本包内脚本的来源

- `.githooks/` 中的 LFS 钩子来自 Git LFS 官方示例；`commit-msg` 为项目自有的治理钩子。
- 其余脚本（`install.*`、`scripts/*`、`longloop/*`、`.opencode/tests/*`）为本仓库原创。

## 六、复核状态

- 最近复核：2026-11-30。
- 若新增联网、下载、子进程或可选依赖，必须同步更新本文件与 `SECURITY.md`。