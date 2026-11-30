# 贡献指南

欢迎提交 PR 和 Issue！

## 快速开始

1. Fork 本仓库
2. 创建分支：`git checkout -b feat/my-feature`
3. 修改文件，运行测试：`pwsh .opencode/tests/T0-static-verify.ps1`
4. 提交 PR

## 提交规范

- **agent 变更**：修改对应的 `.opencode/agents/*.md`
- **命令变更**：修改对应的 `.opencode/commands/*.md`
- **skill 变更**：修改对应的 `.opencode/skills/*/SKILL.md`
- **配置变更**：修改 `opencode.json`，确保 `permissions` 的 `subagent` 白名单同步更新
- **reasoningEffort 变更**：改 agent 推理强度请直接改 `opencode.json` 里 `providers.opencode-go.models.<id>.variants[]` 的 `settings.reasoningEffort`（agent 只引用 `provider/model#variant`）并重启；**不要**在 TUI 手动切「变体 / 推理档」——会覆盖 agent 配置并写入 model 选择缓存（`~/.local/state/opencode/model.json` 等，WSL 走 Linux 路径、Unix 下受 `XDG_STATE_HOME` 影响可重定向），重启仍生效、跨平台一致，会静默顶掉 low→xhigh 矩阵。

## 测试要求

所有 PR 必须通过 Layer 0 静态检查（全部 PASS / FAIL=0；key 走系统级时 WARN 也算过）：

```bash
pwsh .opencode/tests/T0-static-verify.ps1
```

## Issue 规范

- Bug 报告：请附上 OpenCode 版本、错误日志、复现步骤
- 功能请求：请描述场景和期望行为

## 发版规范（CHANGELOG 驱动，全自动）

发版**唯一入口**是 `CHANGELOG.md`：在文件顶部加一个 `## vX.Y.Z（日期）` 节并 push 到 `master`；顺序是**先 CI 后 Release**——CI（`ci.yml`）跑完且为 success 才触发 Release（`workflow_run`），CI 红则 Release 根本不启动。GitHub Actions 会自动打 tag、建 Release、上传 `zip`/`tar.gz` 源码归档。你**不需要**手动打 tag 或手动建 Release。

- **一次一发**：一个 PR / 一次提交只新增一个版本节。
- **不要手动打 tag**：手动 `git push` 的 `v*` tag 不会再触发发版（发版只由 CI 完成事件触发）。
- **顺序不可颠倒**：Release 不再由 push 直接触发；CI 未跑完/未通过时不会有 Release。本地一键脚本 `pwsh scripts/release.ps1` 会先等 CI 绿、再等 Release。
- **发版门禁**：发版前跑 Layer 0 静态检查，失败则中止发版。
- **预演（dry-run）**：仓库 `Actions → Release → Run workflow`，勾 `dry_run`，只打印将发版本号、不真正发版。
- **已发版后补说明**：改同名 CHANGELOG 节**不会**回更 Release body，请直接到 GitHub Releases 页手动编辑。
- **回滚**：`git push -d origin vX.Y.Z` 删 tag，并在 Releases 页删对应 Release（不会自动撤回）。
- **CHANGELOG 铁律**：双语（中文 + 英文，用 `<details>` 折叠分隔）、文件名固定、顶部第一条 `## v` 必须是版本号；非版本标题（如 `## 路线图`）放版本节**之下**，解析器自动忽略。

### 本地发版提醒（防忘，可选）

> 仓库已移除 `.githooks`（本地个人工作流）。发版机制完全由 CI 负责：push `master` 且 `CHANGELOG.md` 头部版本号变更时，`release.yml` 自动打 tag + 建 Release。

## 假绿清单（看起来通过了，其实没验）

1. **断言写在 `exit` 之后 = 死码**。本项目踩过两次：T0 的 `exit ($fail -gt 0)` 后面追加的断言从未执行，绿灯是假的。T0 现有元断言「exit 唯一且在最后」。
2. **汇总行在断言之前打印 = 少算**。汇总块必须紧贴 `exit` 之前，否则计数不含新增断言。
3. **卫生闸扫的是 `git ls-files`，不是磁盘**。新写的、还没 `git add` 的文件不在扫描范围；T0 的「未跟踪且未被忽略 = 0」就是补这个。
4. **SKIP ≠ PASS**；退出码含义按脚本而定，别把「没跑」当「过了」。
5. **过拟合的绿灯**：只测紧贴本次实现的形态、或为让绿灯成立去改判据/补豁免，只证明想象力不够。反向验证（故意改错必须判红）才算证据。
6. **单测绿 ≠ 端到端绿**：静态断言管形状，行为要至少一次真实 `opencode run` 探针。

## 开源卫生（公开面纪律）

- 仓库是公开的，读者只有代码：**不写内部称呼、对话原话、本机路径（盘符/家目录）、主机名**。
- 提交身份用 GitHub noreply：`git log --format='%ae' | sort -u` 只应出现 `@users.noreply.github.com`。
- 想忽略的东西，规则必须写进 `.gitignore`；`.git/info/exclude` 只在本机生效，T0 会查逃逸。
- 新增联网/下载/子进程/可选依赖时，同步改 `SECURITY.md` 与 `THIRD-PARTY-NOTICES.md`。
- 发布前读 `RELEASING.md`。
## 多语言规范

本项目面向多语言用户，但**包版本号单一、贯穿所有语言**，不按语言拆 repo / tag / Release。

- **版本真相源**：`CHANGELOG.md` 双语（中文 + 英文，`<details>` 折叠），文件名固定。
- **部署手册**：已移除。部署指南见 README「30-second deploy」节与 `docs/README-details.md`（双语）；文档事实源=仓库 `.opencode/agents/` 与 `opencode.json`。
- **README**：根 `README.md` 为英文首页；中文 `README.zh.md`；其他语言 `README.<lang>.md`。
- 翻译进度与约定见 [`docs/TRANSLATION.md`](docs/TRANSLATION.md)。

## License

提交即同意 [MIT License](LICENSE)。
