# RELEASING · 维护者发布手册

> 两个公开面：**GitHub 仓**（全部受控文件，人人可读）与 **发布包** `core.tar.gz`（`scripts/clone-core.ps1` 按 `scripts/core-paths.txt` 清单打包）。
> 执行体是 `scripts/release.ps1` 与 `.github/workflows/release.yml`；本文只写「为什么」与「失败怎么处置」，判据在脚本与 T0 里，不在此重抄。

---

## 0. 一次发布要满足的前提

| 项 | 怎么满足 |
|---|---|
| 工作树干净 | 发出去的必须是**提交态**，否则包里混着未提交改动 |
| 版本号一致 | `CHANGELOG.md` 顶部 `## vX.Y.Z（YYYY-MM-DD）` 就是唯一判据（release.yml 从它取 tag） |
| 本版有双语条目 | CHANGELOG 顶部块含 `🇬🇧 English` 与 `🇨🇳 中文` 两个 `<details>` |
| Layer0 全绿 | `pwsh .opencode/tests/run-all.ps1`（0 token，CI 同命令） |
| 公开面卫生闸绿 | T0 的「开源卫生」段（未跟踪文件 / exclude 逃逸 / 提交身份 / 公开面词表） |
| `gh` 可用 | 用来等 CI、建 Release、交叉验证 |
| 凭据 | 只放环境变量或 `~/.config/opencode`，**不进仓库**（见 §4） |

发布器只拦最会翻车的几条（工作树、版本、Layer0），**它不替你做全量回归**。

---

## 1. 先预演，再真发

```powershell
git status --short              # 必须空
pwsh .opencode/tests/run-all.ps1
pwsh scripts/release.ps1        # 推 master + 轮询 workflow 到出 URL
```

`release.ps1` 失败时**先 `git ls-remote` 核对**——报错不等于没推上去。

---

## 2. 步骤，以及哪一步可以重来

| 步 | 做什么 | 失败了怎么办 |
|---|---|---|
| ① 前置 | 干净工作树 / 版本 / Layer0 / 卫生闸 | 直接修，**什么都没有发生** |
| ② push | 推 `HEAD:master` | 网络层问题；先 `git ls-remote` 核对 |
| ②.5 CI | `ci.yml` 自动跑（push 触发） | 红了就修，**Release 不会被触发**（workflow_run 只在 CI success 后启动） |
| ③ Release | `release.yml` 由 CI 完成事件触发，打 tag + 建 Release | 已推上去；修完重跑，**不要手动 `git tag`**（tag 已存在会让 workflow exit 128） |
| ④ 交叉验证 | 远端 master 含本地 HEAD / Release 在位 / 附件齐 | 只读，可重跑 |

**顺序不能换**：版本号与发布说明必须在 push 之前定稿——tag 与 Release 发出去就改不回来。

---

## 3. 开源卫生：两个公开面、两份黑名单、一条铁律

### 两个公开面，口径不同

| 公开面 | 谁看得见 | 覆盖面 |
|---|---|---|
| **GitHub 仓** | 所有人 | 全部受控文件（含 `tests/` `scripts/` `.github/` `install.*`） |
| **发布包 core.tar.gz** | 装了的人 | 受控文件减去 `scripts/core-paths.txt` 未列的部分 |

🔴 **别只盯着包。** `tests/` 与 `scripts/` 不进包，但在 GitHub 上人人可读。

### 两份黑名单，只有一份会跟着克隆走

| 文件 | 随仓库走？ | 纪律 |
|---|---|---|
| `.gitignore` | ✅ | **想忽略的东西，规则必须写在这里** |
| `.git/info/exclude` | ❌ 只这台机器 | **不许放任何「真要挡」的规则**；T0 会查它的每条规则是否在 `.gitignore` 里也有 |

### 一条铁律：写「为什么」，不写「谁跟我说的」

公开面不写**内部称呼、对话原话、本机路径（盘符/家目录）、主机名、显卡型号**。要表达同样的意思，写「2026-11-30 实测」而不是「XX 反馈」。T0 的公开面词表扫描管这件事。

### 已推送的历史改不动，闸也不假装能改

- **未推送** → 判红，`git rebase` 改掉再推（代价为零）；
- **已推送** → 只报数、不判红（改它要 force push + 重建 tag，那是维护者的决定）。

### 二进制也要查

`.github/` 里的 PNG 可能带 `tEXt`/`zTXt`/`iTXt` 块，里面可能有本机路径或提示词原文。`scripts/verify-images.ps1` 只允许结构性块，见到文本块判红。

---

## 4. 凭据纪律

- 不提交任何 key/token；用 `{env:NAME}` 或 `{file:~/.secrets/...}` 引用。
- `install.ps1`/`install.sh` 写入的是占位符 `<YOUR_GO_API_KEY>`，真实 key 由用户在本地替换。
- 发布用 `gh` 的既有权限，不在仓库内存任何 PAT。

---

## 5. 发布后

- 确认 Release 页面附件齐（`core.tar.gz` + 自动生成的 Source code zip/tar.gz）。
- 若 Release 缺失或 workflow 失败：`gh release create <ver> <core.tar.gz> --title <ver> --notes-file <notes>`（附件用**位置参数**）。

---

## 6. 想回退怎么办

- 代码回退：`git revert` 新提交，再走一次发布（版本号 +1）。
- 已发版本不可复用版本号；只能发新版本。