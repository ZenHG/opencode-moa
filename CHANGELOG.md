# Changelog

<details open>
<summary>🇬🇧 English</summary>

## Versioning rules

- Format: `v0.X.Y` (SemVer: major.minor.patch)
- Patch (Y): fixes, doc updates, config tweaks
- Minor (X): new features, model changes, agent changes
- Major: architectural rewrite
- No version skips; each change bumps exactly one level

### Entry structure

- One entry per release: `## v0.X.Y（YYYY-MM-DD）` (level-2 heading; fullwidth parentheses around the date).
- Two collapsible blocks per entry: English `<details open>` (expanded by default) then Chinese `<details>` (collapsed by default).
- One-line summary at the top of each block (plain text, not bold).
- Changes go under `###` category headings (e.g. `New agents`, `Fix`, `Docs`) — short category words + optional `(parenthetical note)`. Do not number headings (e.g. `### 1.`).
- Severity-ordered changes use `### Critical (P0)` / `### High (P1)` / `### Low (P2)`, each listed once in P0→P1→P2 order (never interleaved or repeated).
- Entries separated by `---`; keep one blank line between `</details>` and `---`, and between `---` and the next `##` heading (missing blanks make the heading render as a code block).

</details>

<details>
<summary>🇨🇳 中文</summary>

## 版本规范

- 格式：`v0.X.Y`（语义化版本：主版本.次版本.修订号）
- 修订号（Y）：小修、文档更新、配置调整
- 次版本号（X）：新增功能、模型调整、agent 改动
- 主版本号：架构重构
- 不跳版本号，每次改动只升一级

### 条目结构

- 每个版本一条：`## v0.X.Y（YYYY-MM-DD）`（二级标题；日期用全角括号）。
- 每条含两个折叠块：英文 `<details open>`（默认展开）在前，中文 `<details>`（默认折叠）在后。
- 每个块顶部一句摘要（纯文本，不加粗）。
- 变更用 `###` 分类小标题组织（如 `新增 agent`、`修复`、`文档`）：简短分类词 + 可选（括号说明）。不要用数字编号（如 `### 1.`）。
- 按严重度排序时用 `### 致命（P0）` / `### 高（P1）` / `### 低（P2）`，各只出现一次、按 P0→P1→P2 排列（不穿插、不重复）。
- 版本之间用 `---` 分隔；`</details>` 与 `---` 之间、`---` 与下一个 `##` 标题之间各留一个空行（缺空行会导致标题被渲染成代码块）。

</details>
---

## v0.0.29（2026-11-30）

<details open>
<summary>🇬🇧 English</summary>

Two post-0.0.28 fixes found by a real shallow-clone + install walkthrough.

### Fix (P1)
- `install.ps1` / `install.sh` embedded config re-synced with `opencode.json`: added the 5 missing denies (`Get-Content *.env*`, `Select-String *env*`, `type *.env*`, `pwsh *..*`, `rg *--pre*`) and removed the 3 substring allows (`*$env:TEMP*`, `*$env:TMP*`, `*/tmp/*`). A fresh install had 61 rules vs the repo's 63 — a silent permission drift.
- T0 now asserts the embedded rules **rule-by-rule** (sorted set equality) instead of only counting them, so drift fails the gate.

### Fix (P2)
- 门童 had two output formats (`[Stage:]`/`[Pipeline]` block plus `---闸门---`), so the protocol section was never emitted. Merged into a single `---闸门---` section carrying `gate/verifier/exit/summary/reason/stage/pipeline`; the duplicate definition is gone and the matrix/T0 assert the merged shape.

</details>

<details>
<summary>🇨🇳 中文</summary>

0.0.28 之后的两处修复，由「浅克隆 + 真实安装 + 简单使用」实测发现。

### 修复（P1）
- `install.ps1` / `install.sh` 内嵌配置与 `opencode.json` 重新同步：补 5 条缺失 deny（`Get-Content *.env*`、`Select-String *env*`、`type *.env*`、`pwsh *..*`、`rg *--pre*`），去掉 3 条子串 allow（`*$env:TEMP*`、`*$env:TMP*`、`*/tmp/*`）。新装出来 61 条 vs 仓库 63 条——静默的权限漂移。
- T0 改为**规则级等值断言**（排序后逐条比对），数量相同但内容不同也会红。

### 修复（P2）
- 门童存在两套输出格式（`[Stage:]`/`[Pipeline]` 代码块 + `---闸门---`），导致协议节从不出现。合并为单一 `---闸门---` 节（gate/verifier/exit/summary/reason/stage/pipeline），删除重复定义，matrix 与 T0 断言合并后的形态。

</details>

---

## v0.0.28（2026-11-30）

<details open>
<summary>🇬🇧 English</summary>

Replaced self-assessed confidence with verify-first routing and evidence-root bookkeeping; 置信度评估 agent removed (22 → 21 agents).

### Breaking (P0)
- 门童: verify-first (run `repro` verifier, deliver on pass) + computable routing metrics (evidence parse rate / verified rate / verifier pass rate). Self-scoring removed.
- 残差提取: output `---断言与证据根---` with claims / evidence_roots (deduped by `kind+ref`) / conflicts.
- 融合层 ×3: `---冲突集---` section, conflicts sorted and passed through unresolved (`resolved: false`); no voting as justification.
- 旗舰·质检: certificate (`claim/result/rerun/judge`) + dual-source replication for P0/P1; permissions inverted to read-allowed / edit-denied.
- `置信度评估` agent deleted; subagent whitelist 21 → 20; agent overrides 16 → 15.

### Docs
- AGENTS.md, README×7 (21 agents), CHANGELOG synced.

</details>

<details>
<summary>🇨🇳 中文</summary>

用 verify-first 路由与证据根记账取代自评置信度；删除 置信度评估 agent（22 → 21 个 agent）。

### 破坏性变更（P0）
- 门童：verify-first（跑 `repro` 验证器，通过即交付）+ 可计算路由判据（证据可解析率/已验证率/验证器通过率），自评作废。
- 残差提取：输出 `---断言与证据根---`（claims / evidence_roots 按 `kind+ref` 去重 / conflicts）。
- 融合层 ×3：新增 `---冲突集---`，冲突排序后不消解（`resolved: false`）；禁止以票数作通过理由。
- 旗舰·质检：证书（`claim/result/rerun/judge`）+ P0/P1 双源复现；权限反转为「能读不能写」。
- 删除 `置信度评估`；subagent 白名单 21 → 20；agent override 16 → 15。

### 文档
- AGENTS.md、README×7（21 个 agent）、CHANGELOG 同步。

</details>

---

## v0.0.27（2026-11-30）

<details open>
<summary>🇬🇧 English</summary>

Narrowed the execution surface: 工具人 gets 10 forensic shell commands, `npm run *` downgraded, destructive commands denied.

### Breaking (P0)
- Global `permissions`: `npm run *` replaced by `npm run test *` + `npm run build *`; deny backstop appended for `git push *`, `git reset --hard *`, `git clean -*`, `rm -rf *`, `rm -fr *`, `format *`, `shutdown *`.
- 工具人 / 工具人-mimo: base `shell: deny` kept, plus exactly 10 forensic allows (git status/diff/log, grep, rg, Select-String, ls, Get-ChildItem, Get-Content, `pwsh .opencode/tests/*`). No npm, no rm.

### Fix
- Nine agent frontmatters had `effect: deny` and the next `- action:` on one line (invalid YAML); split correctly.

### Docs
- Documented that `permissions` is a guardrail, not a wall: agent-level deny is bypassable via subagents. Independence is now a structural property (separate sessions + inline-only material + provenance), not a permission claim. Known gap (chained commands slip through allow) recorded in T3 A8.

</details>

<details>
<summary>🇨🇳 中文</summary>

收窄执行面：工具人拿到 10 条取证 shell 命令，`npm run *` 降级，灾难性命令 deny。

### 破坏性变更（P0）
- 全局 `permissions`：`npm run *` 换成 `npm run test *` + `npm run build *`；末尾追加 deny 兜底（`git push *`、`git reset --hard *`、`git clean -*`、`rm -rf *`、`rm -fr *`、`format *`、`shutdown *`）。
- 工具人 / 工具人-mimo：保留 `shell: deny` 基底，追加恰好 10 条取证 allow（git status/diff/log、grep、rg、Select-String、ls、Get-ChildItem、Get-Content、`pwsh .opencode/tests/*`）。无 npm、无 rm。

### 修复
- 九个 agent frontmatter 的 `effect: deny` 与下一行 `- action:` 挤在同一行（非法 YAML），已拆行。

### 文档
- 明确 `permissions` 是护栏不是墙：agent 级 deny 可经子代理绕过。独立性改为结构性属性（独立会话 + 只内联 + 证据根记账），不再当权限主张。已知缺口（链式命令穿过 allow）由 T3 A8 钉住。

</details>

---

## v0.0.26（2026-11-30）

<details open>
<summary>🇬🇧 English</summary>

Migrated the whole integration surface to OpenCode V2 native config; five retired Go models replaced.

### Breaking (P0)
- `opencode.json` converted to V2: ordered `permissions` array (`bash`→`shell`, `task`→`subagent`), `agents` overrides, `experimental.subagent_depth`/`todo`, `compaction.buffer`, `snapshots`, `mcp.servers`.
- Agent frontmatter converted: `model: provider/model#variant`; `temperature`/`reasoningEffort` moved into `providers.opencode-go.models.<id>.variants` (18 variants); `lsp` dropped.
- Retired models replaced: `deepseek-v4-flash`→`deepseek-v4.1-flash`, `kimi-k2.6`→`kimi-k3.1-pro`, `mimo-v2.5`→`mimo-v2.6-flash`, `mimo-v2.5-pro`→`mimo-v2.6-pro`, `qwen3.7-max`→`qwen3.8-max`; `旗舰·融合` moved to `kimi-k3.1-pro` for a higher Go quota.

### New
- `scripts/sync-go-catalog.ps1` + `.opencode/tests/go-catalog.json`: Go model catalog snapshot as the single source of truth (layer0 reads it offline).

### Fix
- `long-loop.ps1` adapted to the V2 CLI: `--server` instead of `OPENCODE_PORT`, `OPENCODE_PASSWORD`, positional directory argument, lowercase `--log-level`.

### Docs
- README×7 model display names, `AGENTS.md`, `docs/README-details*`, `docs/TRANSLATION.md` synced; T1 `displayToModel` updated.

</details>

<details>
<summary>🇨🇳 中文</summary>

整套集成面迁移到 OpenCode V2 原生配置；五个已下架的 Go 模型换型。

### 破坏性变更（P0）
- `opencode.json` 转 V2：有序 `permissions` 数组（`bash`→`shell`、`task`→`subagent`）、`agents` override、`experimental.subagent_depth`/`todo`、`compaction.buffer`、`snapshots`、`mcp.servers`。
- Agent frontmatter 转 V2：`model: provider/model#variant`；`temperature`/`reasoningEffort` 下沉到 `providers.opencode-go.models.<id>.variants`（18 个 variant）；删除 `lsp`。
- 下架模型换型：`deepseek-v4-flash`→`deepseek-v4.1-flash`、`kimi-k2.6`→`kimi-k3.1-pro`、`mimo-v2.5`→`mimo-v2.6-flash`、`mimo-v2.5-pro`→`mimo-v2.6-pro`、`qwen3.7-max`→`qwen3.8-max`；`旗舰·融合` 换到 `kimi-k3.1-pro`（Go 月额度更高）。

### 新增
- `scripts/sync-go-catalog.ps1` + `.opencode/tests/go-catalog.json`：Go 模型目录快照作为单一事实源（layer0 离线只读）。

### 修复
- `long-loop.ps1` 适配 V2 CLI：`--server` 取代 `OPENCODE_PORT`、`OPENCODE_PASSWORD`、目录走位置参数、`--log-level` 小写。

### 文档
- README×7 模型显示名、`AGENTS.md`、`docs/README-details*`、`docs/TRANSLATION.md` 同步；T1 `displayToModel` 更新。

</details>

---

## v0.0.25（2026-08-12）

<details open>
<summary>🇬🇧 English</summary>

Executor temp-file policy tightened: random external writes (e.g. `$env:TEMP\...`) were being blocked by the `external_directory` permission (default `ask`) and pushed 旗舰·执行 into un-auditable workarounds (inline `python -c` injection). New implementation rule 4: intermediate artifacts default to project-local `.moa/tmp/` (gitignored, cleaned at delivery); external writes allowed only in opencode's pre-approved temp directory; inline-injection workarounds banned so commands stay auditable.

### Fix

- 旗舰·执行 implementation rule 4: temp artifacts default to `.moa/tmp/`; external paths limited to opencode pre-approved temp directory; inline-injection workarounds banned (auditability)
- `.gitignore`: register `.moa/tmp/` (keeps LongLoop footprint boundary diff clean)

</details>

<details>
<summary>🇨🇳 中文</summary>

执行层临时文件策略收口：随机外部路径写入（如 `$env:TEMP\...`）会被 `external_directory` 权限（默认 ask）拦截，把旗舰·执行逼进不可审计的绕行（python -c 内联注入）。新增实现规则 4：中间产物默认写项目内 `.moa/tmp/`（gitignore 不入库，交付清理）；确需项目外仅限 opencode 预批准临时目录；禁止内联注入绕行权限，命令必须可审计。

### 修复

- 旗舰·执行实现规则 4：临时产物默认 `.moa/tmp/`；外部路径仅限 opencode 预批准临时目录；禁止内联注入绕行（可审计性）
- `.gitignore` 登记 `.moa/tmp/`（防污染 LongLoop 足迹边界比对）

</details>

---

## v0.0.24（2026-08-11）

<details open>
<summary>🇬🇧 English</summary>

Permission fix: executors (旗舰·执行 etc.) were blocked from writing temp files because the global bash whitelist only covered read-only commands — any other command (e.g. `Set-Content $env:TEMP\...`) fell to the `*: ask` fallback and was denied unattended. Adds three temp-write allow rules (`*$env:TEMP*` / `*$env:TMP*` / `*/tmp/*`) to the global bash section in `opencode.json` + both installers, keeping delete commands (`rm`/`del`/`Remove-Item`/`rd`/`rmdir`) as ask/deny on top so temp deletion still requires confirmation.

### Fix

- Global bash whitelist: allow writes under `$env:TEMP` / `$env:TMP` (Windows) and `/tmp/` (Unix) — shared by all executor agents (旗舰·执行 / 闪电侠 / 工具人×2 / 前端·还原); delete rules still override (temp deletion stays ask/deny)
- Sync: `install.ps1` uses single-quoted keys (`'*$env:TEMP*'`) to prevent PowerShell variable expansion; `install.sh` MOA_JSON (single-quoted heredoc) written literally
- Test: T3 baseline comment updated 13 allow → 16 allow (no assertion changes)

</details>

<details>
<summary>🇨🇳 中文</summary>

权限修复：执行类 agent（旗舰·执行等）写临时文件被拦截——全局 bash 白名单只覆盖只读命令，其余命令（如 `Set-Content $env:TEMP\...`）落到 `*: ask` 兜底，无人值守时即被拒。全局 bash 段（opencode.json + 两个安装脚本）新增三条临时目录写入 allow（`*$env:TEMP*` / `*$env:TMP*` / `*/tmp/*`），删除类命令（`rm`/`del`/`Remove-Item`/`rd`/`rmdir`）仍压在其上保持 ask/deny——临时目录内删除依旧需要确认。

### 修复

- 全局 bash 白名单：允许写入 `$env:TEMP` / `$env:TMP`（Windows）与 `/tmp/`（Unix）——对所有执行类 agent（旗舰·执行 / 闪电侠 / 工具人×2 / 前端·还原）生效；删除规则仍在后覆盖（temp 内删除保持 ask/deny）
- 同步面：`install.ps1` 用单引号键（`'*$env:TEMP*'`）防 PowerShell 变量展开；`install.sh` 的 MOA_JSON（单引号 heredoc）直接书写
- 测试：T3 基线注释 13 allow → 16 allow（断言逻辑未改）

</details>

---

## v0.0.23（2026-08-05）

<details open>
<summary>🇬🇧 English</summary>

LongLoop state machine upgrade (M1+P0): roadmap gains source tiers + dependency constraints + repro acceptance criteria, blockers gain machine-readable failure classification, footprints gain boundary lines, and `moa_finish` is now evidence-gated with a single source of truth for evidence regexes. Also ships the one-shot release script, core-file-list single source of truth, and first-run experience fixes for cross-platform users.

### New

- **LongLoop M1+P0 (roadmap source tiers / dependencies / evidence gate)**:
  - `moa_roadmap_add`: `source` (user|self-discovery), `depends_on` (dangling refs rejected), `repro` (acceptance criteria) — 门童 selects tasks honoring dependency constraints + user-source priority
  - `moa_blockers_add`: `failure_type` (infra/code/permission/resource/deadlock/unknown) + `wait_reason` (user/external/resource/internal) — machine-readable, drives waiting-user / retry decisions
  - `moa_footprint_append`: `boundary` param + boundary line in output (scope-creep detection, diffed against round-start HEAD)
  - `moa_finish`: evidence-gated — done tasks must have a resolvable evidence ref in 足迹 (commit:/smoke:/pr:/run:), `legacy` note exempts
  - **Evidence regex single source of truth**: `.opencode/tests/manifest.json` `evidence_regex` — read by both `server.js` finish validation and `verify-evidence-refs.ps1` (no separate copies)
  - `verify-evidence-refs.ps1` (new): resolves footprint refs (commit sha via rev-parse, artifact paths non-empty); `verify-protocols.ps1` / `verify-frontmatter.ps1` / `verify-moa-output.ps1` (new) + `manifest.json` Layer0 driver
  - `.githooks/commit-msg` governance hook (new): commits touching sensitive paths (`opencode.json` / `.opencode/` / `install.*` / `.githooks/`) require the `[governance]` marker; `.gitattributes` registers `.githooks/*` eol=lf
- **Release tooling**: `scripts/release.ps1` one-shot release (push master → auto tag → create Release → poll workflow to URL; never hand-tag); `scripts/core-paths.txt` single source of truth shared by `clone-core.ps1` sparse clone and `release.yml` archive (prevents missing files in shipped tarballs)

### Fix

- **First-run experience (cross-platform)**: `scripts/core-paths.txt` adds `.opencode/tests` (sparse-clone users lost the test system + evidence regex source that `server.js` needs at runtime); `install.ps1` adds an `[1.5/3]` opencode CLI check (missing → guidance, non-blocking); `install.sh` adds a pwsh/opencode environment check (Windows must use official MSI; opencode missing → npm/curl guidance)
- `clone-core.ps1`: `|| throw` → `|| { throw }` (throw is a keyword, not a command); sparse-checkout switched to `--no-cone` for exact matching (strict minimal — core list + `.gitattributes` only, no parent-dir expansion)
- Docs: `longloop/docs/长程自完善-自举设计草案.md` removed

### Docs

- `README.md`: dependency table now mandates official MSI for PowerShell 7+ on Windows (no zip builds — missing installer/PATH handling breaks scripts); macOS `brew install --cask powershell`

</details>

<details>
<summary>🇨🇳 中文</summary>

LongLoop 状态机升级（M1+P0）：roadmap 增加来源分级 + 依赖约束 + repro 验收判据，blockers 增加机器可读失败分类，足迹增加边界行，`moa_finish` 改为证据门（证据正则单一事实源）。另含一键发版脚本、核心文件清单单一事实源、以及跨平台用户的首次运行体验修复。

### 新增

- **LongLoop M1+P0（来源分级 / 依赖约束 / 证据门）**：
  - `moa_roadmap_add`：`source`（user/self-discovery）、`depends_on`（悬空引用拒绝）、`repro`（验收判据）——门童按依赖约束 + user 来源优先选任务
  - `moa_blockers_add`：`failure_type`（infra/code/permission/resource/deadlock/unknown）+ `wait_reason`（user/external/resource/internal）——机器可读，驱动 waiting_user / 重试决策
  - `moa_footprint_append`：`boundary` 参数 + 输出边界行（范围蔓延检测，与轮初 HEAD 快照比对）
  - `moa_finish`：证据门——done 任务须在足迹有可解析证据 ref（commit:/smoke:/pr:/run:），note 含 legacy 豁免
  - **证据正则单一事实源**：`.opencode/tests/manifest.json` 的 `evidence_regex`——`server.js` finish 校验与 `verify-evidence-refs.ps1` 同源读取（禁止各自另写）
  - `verify-evidence-refs.ps1`（新增）：解析足迹 ref（commit sha 经 rev-parse、产物路径非空）；`verify-protocols.ps1` / `verify-frontmatter.ps1` / `verify-moa-output.ps1`（新增）+ `manifest.json` Layer0 驱动
  - `.githooks/commit-msg` 治理钩子（新增）：改动敏感路径（`opencode.json` / `.opencode/` / `install.*` / `.githooks/`）的 commit 须含 `[governance]` 标记；`.gitattributes` 登记 `.githooks/*` eol=lf
- **发版基建**：`scripts/release.ps1` 一键发版（推送 master → 自动打 tag → 建 Release → 轮询到 URL；严禁手动 tag）；`scripts/core-paths.txt` 单一事实源（`clone-core.ps1` 稀疏克隆与 `release.yml` 归档共享，防发版漏文件）

### 修复

- **首次运行体验（跨平台）**：`scripts/core-paths.txt` 补 `.opencode/tests`（稀疏克隆用户丢失测试体系 + `server.js` 运行时依赖的证据正则源）；`install.ps1` 加 `[1.5/3]` opencode CLI 检查（缺失给指引不阻断）；`install.sh` 加 pwsh/opencode 环境检查（Windows 必须官方 MSI；opencode 缺失给 npm/curl 指引）
- `clone-core.ps1`：`|| throw` 改 `|| { throw }`（throw 是关键字不能作命令）；稀疏克隆改 `--no-cone` 精确匹配（严格最小——仅 core 清单 + `.gitattributes`，不展开父目录）
- 文档：删除 `longloop/docs/长程自完善-自举设计草案.md`

### 文档

- `README.md`：依赖表明确 Windows 上 PowerShell 7+ 必须官方 MSI 安装（勿用 zip 构建——缺安装器/PATH 处理会弄坏脚本）；macOS `brew install --cask powershell`

</details>

---

## v0.0.22（2026-08-03）

<details open>
<summary>🇬🇧 English</summary>

Zero-knowledge bootstrap for LongLoop — `longloop/bootstrap.ps1` takes an unfamiliar project and produces the state, baseline, and probe skeleton the loop needs, no goal required. Also ships cross-platform hardening of the loop scripts (Unix-safe path/exe handling, ExecutionPolicy-safe invocation, BOM/lock robustness) and dependency check-then-install (see Fix).

### New

- **`longloop/bootstrap.ps1`**: content-probing health scan (8 markers: oversized files >800 lines / long lines >200 chars / TODO density / empty catch / debug console logs / hardcoded secrets / swallowed failures (`|| true`) / deep nesting, excluding .git/node_modules/.moa/.opencode/build artifacts) → 8-dimension health score (/10, secrets > 0 zeroes the score) → candidate improvement list (c1-c8, each with file:line evidence and L1/L2 risk) → Onboarding questions (how to run / optional goal / authorization boundary / budget rounds) → interactive pre-review (y/N per candidate, `-AutoAccept` accepts all) → writes `state.json` (with `onboarding` + `baseline` fields), `health-baseline.json`, 足迹.md, and a `probes/` skeleton (README protocol + `check-syntax.ps1` with per-language parse checks)
- **`-ScanOnly` mode**: machine-checkable regression judge for every loop round — re-scans, appends score to `history` (last 30), prints JSON `{score, delta, regressed}`; regression = 2 consecutive drops (single-round noise tolerated); bootstrap self-copies into the user project (`.moa/longloop/bootstrap.ps1`) so rounds don't depend on this repo
- **Bootstrap protocol in the loop** (`long-loop.ps1` prompt section + 门童.md 长程循环模式): when state has `onboarding` — each round starts with evidence gathering that also runs probes + ScanOnly snapshot (delta/regressed inlined); task `done` requires probes all-green AND no regression (else rollback + negative footprint); authorization tiers L1/L2/L3 (out-of-tier → blockers, keep working); three-element round validity (artifact + verification + state writeback); soft-wall pre-review (exhausted roadmap → new candidates go to a pending-pre-review area, never auto-expanded)
- **Anti-fake-green (负对照)**: every probe must be built with a negative control once at first construction — a known-bad sample (broken bracket / guaranteed failure) placed in `probes/.fixtures/` (not gitignored, user-reviewable) proving the probe can actually turn red; a probe that cannot turn red (no-op / false-positive green) is invalid and must be rebuilt; later rounds only run positive checks

### Fix

- `opencode.json` / `install.ps1` / `install.sh`: 旗舰·执行 override gains `moa-loop_*: allow` (was only `*_*: deny`) — without it the executor's MoA state writes were locked out by the wildcard deny and the long-loop state machine was broken
- `T0-static-verify.ps1`: new assertions for the YAML `task` whitelist contract (8 opinion agents `task: {工具人, 视觉翻译: allow}`, fusion/analysis 6 agents `task: deny`, 旗舰·质检 `task: {工具人: allow}`, 旗舰·执行 `task: deny`) + executor `moa-loop_*: allow` exception
- 门童.md: inline-material rule corrected (analysis layer added; tool layer only gets task descriptions) + 长程循环模式 section
- 门童.md: task retry rule now also fires on `terminated`/network errors — a dropped SSE stream raises a bare `TypeError: terminated` that the SDK's error classifier (v1.18.10) does not map to a retryable error, so subagents previously failed instantly with no retry; the concierge now re-sends the same prompt once per the fault-tolerance rules (README-details 双语 document the transient-error retry behavior)
- **Cross-platform hardening (longloop scripts + installers)**: `long-loop.ps1` — Unix-safe `Get-OpencodeBin` (npm-global both `opencode`/`opencode.exe`, fallbacks `~/.opencode/bin` / `~/.local/bin`), .ps1-shim invocation via `pwsh -NoProfile -File` (ExecutionPolicy protection), inline state fallback rewritten as here-string (was literal `\n`); `bootstrap.ps1` — exclusion regex rewritten as cross-platform path-segment matching (works with `/` and `\`), probe template `python3`-first, auto `-NonInteractive` when stdin is redirected (CI/pipes), probe regex unified with the health scan (`bin|obj`); `server.js` — Node >=14 startup check, 30s stale `.lock` expiry, BOM stripping on read, tmp cleanup + explicit error when rename fails (file locked), footprint append moved under the lock, state dir auto-created; `package.json` adds `engines.node >= 14`; `.gitattributes` — `* text=auto` + `eol=lf` for scripts/config (ps1/psm1/sh/js/json/md/yml/yaml) to keep line endings consistent cross-platform
- **Dependency check-then-install**: `install.ps1` gains `-InstallNode` (auto-installs the official Node.js MSI when missing or <14) and `-InstallDeps` (pwsh+node in one shot), plus a default Node.js check in the verification section; `install.sh` gains `--install-jq` (auto-installs jq via apt-get/brew/dnf when missing, then retries the merge) plus a Node.js check; README×7 install commands document the new flags

### Docs

- `longloop/docs/长程自完善.md` / `LongLoop.md`: quick-start adds bootstrap usage; state protocol documents `onboarding`/`baseline` fields and the baseline `history` array
- `longloop/docs/长程自完善-自举设计草案.md`: v3.1 revision (static-layer acceptance line / snapshot aggregation rules / soft-wall pre-review boundary / probe self-check timing) from a 74/100 confidence evaluation
- Deployment manual removed: `docs/opencode-moa.md` / `.en.md` and `scripts/sync-docs.ps1` deleted — the manual duplicated agent frontmatter with manual-maintenance drift; the repo itself is the installer, so README "30-second deploy" Method 1 (all 7 languages) now tells the AI to deploy from the real source files (`.opencode/`, `opencode.json`) via `git clone`; synced: README×7, README-details 双语 (Appendix A reference + desktop FAQ), T1-readme-consistency.ps1 (2 deploy-doc checks dropped), release.yml / clone-core.ps1 archive lists, CONTRIBUTING.md, .gitignore

</details>

<details>
<summary>🇨🇳 中文</summary>

LongLoop 零先验自举落地——`longloop/bootstrap.ps1` 面对陌生项目无需目标即可产出循环所需的 state、基线、探针骨架。另含跨平台兼容加固（Unix 路径/执行策略防护/BOM 与锁健壮性）与依赖先检查再安装（见修复）。

### 新增

- **`longloop/bootstrap.ps1`**：内容探测健康扫描（8 个 marker：超长文件 >800 行 / 超长行 >200 字符 / TODO 密度 / 空 catch / 调试 console 日志 / 硬编码 secret / 吞失败（`|| true`）/ 深层嵌套，排除 .git/node_modules/.moa/.opencode/构建产物）→ 8 维度健康分（/10，secret 任一 >0 直接 0 分）→ 候选改进清单（c1-c8，各带 文件:行 证据 + L1/L2 风险）→ Onboarding 问询（怎么运行 / 目标可选 / 授权边界 / 预算轮数）→ 交互预审（逐条 y/N，`-AutoAccept` 全接受）→ 落盘 state.json（含 `onboarding` + `baseline` 字段）、health-baseline.json、足迹.md、probes/ 骨架（README 协议 + 按语言分派的 check-syntax.ps1）
- **`-ScanOnly` 模式**：每轮循环的机器可判回退判定器——重扫、追加分数到 history（保留 30）、输出 JSON `{score, delta, regressed}`；回退 = 连续 2 轮下降（容忍单轮波动）；bootstrap 自复制到用户项目（`.moa/longloop/bootstrap.ps1`），循环不依赖本仓库
- **循环内自举协议**（long-loop.ps1 协议段 + 门童.md 长程循环模式）：state 含 onboarding 时——每轮先验取证同时跑探针 + ScanOnly 快照（内联 delta/regressed）；任务 done 需探针全绿 且 未回退（否则回滚 + 足迹负结果）；授权分级 L1/L2/L3（超界写 blockers 挂起继续做别的）；轮次三要素（工件 + 验证 + 状态回写）；软墙预审（roadmap 耗尽 → 新候选进待预审区，不自主扩大）
- **防假绿（负对照）**：每个探针首次构建时必须配坏样本负对照——故意断括号/必然失败的构造放 `probes/.fixtures/`（不进 .gitignore，供用户审查），验证探针真能「红」；假绿（探针空跑/误测却报绿）= 无效探针须重建；后续循环只跑正检

### 修复

- `opencode.json` / `install.ps1` / `install.sh`：旗舰·执行 override 补 `moa-loop_*: allow`（原来只有 `*_*: deny`）——没有它执行者的 MoA 状态写入被通配 deny 锁死，长程状态机断链
- `T0-static-verify.ps1`：新增 YAML task 白名单契约断言（意见层 8 个 task{工具人, 视觉翻译}=allow、融合/分析 6 个 task=deny、旗舰·质检 task{工具人}=allow、旗舰·执行 task=deny）+ 执行者 moa-loop_* allow 例外
- 门童.md：内联规则修正（补分析层；工具层只内联任务描述）+ 长程循环模式节
- 门童.md：task 重试规则扩展到 `terminated`/网络错误——SSE 流中断抛出的裸 `TypeError: terminated` 不在 SDK（v1.18.10）错误分类器的可重试列表里，此前子任务直接失败不重试；现在门童按容错规则对同一 prompt 重发一次（README-details 双语已补充瞬时错误重试说明）
- **跨平台兼容加固（longloop 脚本 + 安装器）**：`long-loop.ps1`——Get-OpencodeBin Unix 化（npm 全局兼容 opencode/opencode.exe、回退 `~/.opencode/bin` 与 `~/.local/bin`）、.ps1 shim 经 `pwsh -NoProfile -File` 调用（ExecutionPolicy 防护）、内联 state 回退模板改 here-string（原为字面 `\n` 非法 JSON）；`bootstrap.ps1`——排除正则改跨平台路径段匹配（`/` 与 `\` 皆可）、探针模板 python3 优先、stdin 被重定向时自动启用 `-NonInteractive`（CI/管道）、探针正则与健康扫描统一（补 bin|obj）；`server.js`——Node >=14 启动检查、`.lock` 30s 过期、读取剥 BOM、rename 失败清理 tmp 并明确报错（文件被占用）、足迹追加移入锁内、状态目录自动创建；`package.json` 加 engines.node >= 14；`.gitattributes`——`* text=auto` + 脚本/配置类 `eol=lf`（ps1/psm1/sh/js/json/md/yml/yaml）
- **依赖先检查再安装**：`install.ps1` 新增 `-InstallNode`（node 缺失或 <14 自动下载官方 MSI 静默安装）与 `-InstallDeps`（pwsh+node 一键全装），验证节默认 node 检查；`install.sh` 新增 `--install-jq`（jq 缺失自动 apt-get/brew/dnf 安装后重试合并）+ node 检查提示；README×7 安装命令补充新参数说明

### 文档

- `longloop/docs/长程自完善.md` / `LongLoop.md`：快速开始加 bootstrap 用法；状态协议补充 onboarding/baseline 字段与基线 history 数组说明
- `longloop/docs/长程自完善-自举设计草案.md`：v3.1 修订（静态层验收线 / 快照聚合规则 / 软墙预审边界 / 探针自检时机）——置信度评估 74/100 后修正
- 移除部署手册：删除 `docs/opencode-moa.md` / `.en.md` 与 `scripts/sync-docs.ps1`——手册与 agent frontmatter 重复且手动维护易漂移；仓库本身就是安装器，README「30-second deploy」方式一（7 语言）改为 `git clone` 后让 AI 直接读源文件（`.opencode/`、`opencode.json`）部署；同步面：README×7、README-details 双语（附录 A 引用 + 桌面端 FAQ）、T1-readme-consistency.ps1（删 2 项手册检查）、release.yml / clone-core.ps1 打包清单、CONTRIBUTING.md、.gitignore

</details>

---


## v0.0.21（2026-08-03）

<details open>
<summary>🇬🇧 English</summary>

Consolidate all LongLoop maintenance files into a single top-level `longloop/` directory (driver script + MCP server + docs + templates); shared pipeline templates under `.moa/` (界线.json / 足迹模板.md / 拦路虎模板.md) are untouched.

### Critical (P0)

- **Permission hardening — opinion/fusion layers can no longer self-fetch**: 15 agents (中级·工程/创意/码农/融合, 旗舰·架构/规划/工程/融合/质检, 前端·逻辑/动效/总工, 融合·保底, 残差提取, 置信度评估) now `deny` `read`/`bash`/`grep`/`glob`/`list`/`webfetch`/`websearch`/`edit` via `opencode.json` agent overrides (prevents burning tokens bypassing the tool layer). Agent YAML `task` whitelists are untouched — opinion layers keep `task: {工具人, 视觉翻译: allow}` for evidence gathering, 旗舰·质检 keeps `task: {工具人: allow}` for independent verification, fusion/analysis layers stay `task: deny` (material inlined by 门童). 旗舰·执行 keeps `read`/`bash` (executor). Docs Block 5 is now an exact mirror of `opencode.json` (sync-docs new Gen-Block5; removed old TASK_WHITELIST/PER_AGENT_CONFIG generation). T0 asserts the 15-agent isolation set + executor exception + YAML task-whitelist contract.

### Restructure

- **`longloop/` unified directory**: `scripts/long-loop.ps1` → `longloop/long-loop.ps1`; `mcp/moa-loop/server.js` + `package.json` → `longloop/server.js` + `longloop/package.json`; `docs/长程自完善.md` / `docs/LongLoop.md` / `docs/长程自完善-自举设计草案.md` → `longloop/docs/`; `.moa/longloop/state.template.json` / `足迹模板.md` → `longloop/templates/`
- **Sync'd all references**: `opencode.json` mcp.moa-loop command → `node longloop/server.js`; `clone-core.ps1` sparse list → `longloop`; `.gitignore` docs whitelist → `!longloop/`; README links (7 languages) → `longloop/docs/*`; long-loop.ps1 template fallback path → `$PSScriptRoot/templates/`; `sync-docs.ps1` re-run regenerated `docs/opencode-moa.md` Block 5
- Runtime artifacts stay in user-project `.moa/longloop/` (state.json / 足迹.md / loop.log, git-ignored) — unchanged

</details>

<details>
<summary>🇨🇳 中文</summary>

将全部 LongLoop 维护文件整合到顶层 `longloop/` 单目录（驱动脚本 + MCP server + 文档 + 模板）；`.moa/` 下的全流水线共用模板（界线.json / 足迹模板.md / 拦路虎模板.md）保持不变。

### 致命（P0）

- **权限加固——意见层/融合层禁止自行取料**：15 个 agent（中级·工程/创意/码农/融合、旗舰·架构/规划/工程/融合/质检、前端·逻辑/动效/总工、融合·保底、残差提取、置信度评估）经 `opencode.json` agent override 一律 `deny` `read`/`bash`/`grep`/`glob`/`list`/`webfetch`/`websearch`/`edit`（防绕过工具层烧 token）。agent YAML 的 `task` 白名单未动——意见层保留 `task: {工具人, 视觉翻译: allow}` 取证、旗舰·质检保留 `task: {工具人: allow}` 独立复跑、融合层/分析层保持 `task: deny`（材料由门童内联）。旗舰·执行保留 `read`/`bash`（执行者身份）。docs Block 5 改为 opencode.json 的精确镜像（sync-docs 新增 Gen-Block5，删除旧 TASK_WHITELIST/PER_AGENT_CONFIG 生成）。T0 断言 15 个隔离 agent 集合 + 执行者例外 + YAML task 白名单契约。

### 结构整合

- **`longloop/` 统一目录**：`scripts/long-loop.ps1` → `longloop/long-loop.ps1`；`mcp/moa-loop/server.js` + `package.json` → `longloop/server.js` + `longloop/package.json`；`docs/长程自完善.md` / `docs/LongLoop.md` / `docs/长程自完善-自举设计草案.md` → `longloop/docs/`；`.moa/longloop/state.template.json` / `足迹模板.md` → `longloop/templates/`
- **同步全部引用**：`opencode.json` mcp.moa-loop 命令 → `node longloop/server.js`；`clone-core.ps1` 稀疏清单 → `longloop`；`.gitignore` docs 白名单 → `!longloop/`；README 链接（7 语言）→ `longloop/docs/*`；long-loop.ps1 模板回退路径 → `$PSScriptRoot/templates/`；重跑 `sync-docs.ps1` 重新生成 `docs/opencode-moa.md` Block 5
- 运行时产物仍在用户项目的 `.moa/longloop/`（state.json / 足迹.md / loop.log，已 gitignore）——不变

</details>
---


## v0.0.20（2026-08-01）

<details open>
<summary>🇬🇧 English</summary>

Add a project-level long-running self-improvement loop driven by the concierge (门童), with an on-disk state protocol for unattended multi-hundred-hour iterations.

### New feature

- **scripts/long-loop.ps1**: Driver script for the long-running loop — wakes the concierge (门童) each round via `opencode run` with an unattended scheduling protocol; the concierge routes through the standard MoA pipeline (tool layer evidence → confidence routing → execution) and agents write back to `.moa/longloop/state.json`; supports `-Goal`/`-Dir`/`-Agent`/`-IntervalSec`/`-MaxIterations`/`-MaxHours`/`-DryRun`/`-RunOnce`; stop conditions: `finished`, 4 consecutive rounds with no state change, max iterations/hours; session titles are auto-generated by opencode (no `--title` — the prompt leads with the round's target / next open task, which the title agent summarizes)
- **Desktop app support**: the loop can drive an external `opencode serve` instance (`-ServerPort`/`-ServerPassword` connect to an existing one, `-SpawnServer` starts it automatically) and the desktop app can attach to the same server via Settings → Servers → Add server to watch iterations live; when the requested port is taken, `-SpawnServer` falls back to the next free port and prints the actual URL (no-op fallback also reports a friendly error for the connect mode); known upstream limitation: new loop sessions do not auto-appear in the desktop session list — click "Load more" to refresh (sst/opencode#31073, open)
- **moa-loop MCP control plane**: new `mcp/moa-loop/server.js` (zero-dependency Node stdio MCP server) exposing 8 tools — `moa_state_read`/`moa_roadmap_add`/`moa_roadmap_update`/`moa_blockers_add`/`moa_blockers_resolve`/`moa_footprint_append` (structured entries: what/verify/evidence/negative/next, negative mandatory — no-progress rounds must be recorded honestly)/`moa_heartbeat`/`moa_finish` (guarded finalization: `finished=true` only when all tasks done/blocked and no blockers left) — so executing agents maintain the state machine through tools instead of editing files; registered in `opencode.json` under `mcp.moa-loop` with permission `moa-loop_*: allow` (plus read-only `grep`/`glob`/`list: allow`) so headless rounds never hang on permission prompts
- **State protocol**: `state.json` (goal/phase/roadmap/blockers/finished) is the single source of truth; 足迹.md is an append-only history; blocked work goes to `blockers` and the loop switches tasks; `phase=waiting_user` stretches the interval to 30 min and resumes when the user edits the state file

### New files

- `.moa/longloop/state.template.json`, `.moa/longloop/足迹模板.md` (templates, committed; runtime artifacts are git-ignored)
- `docs/长程自完善.md`, `docs/LongLoop.md` (quick start, protocol, cadence/cost, FAQ)

</details>

<details>
<summary>🇨🇳 中文</summary>

新增「项目级长程自完善」能力：以门童为调度核心的无人值守迭代循环，磁盘状态协议支撑 24 小时不间断推进。

### 新增功能

- **scripts/long-loop.ps1**：长程循环驱动脚本——每轮用 `opencode run` 唤醒门童并注入无人值守调度协议；门童按标准 MoA 流水线路由（工具层取证 → 置信度路由 → 执行）并回写 `.moa/longloop/state.json`；支持 `-Goal`/`-Dir`/`-Agent`/`-IntervalSec`/`-MaxIterations`/`-MaxHours`/`-DryRun`/`-RunOnce`；停止条件：`finished`、连续 4 轮状态无变化、达最大轮数/时长；会话标题由 opencode 自动生成（不传 `--title`，prompt 首句引导本轮目标/下一个 open 任务，title agent 自动概括）
- **桌面版支持**：循环可驱动独立 `opencode serve` 实例（`-ServerPort`/`-ServerPassword` 连接已有实例，`-SpawnServer` 自动拉起），桌面版可通过 Settings → Servers → Add server 挂载同一实例实时查看迭代进度；请求端口被占用时 `-SpawnServer` 自动顺延到下一个空闲端口并打印实际地址（连接模式则给出友好报错）；已知上游限制：循环新建会话不会自动出现在桌面版会话列表——需手动点「加载更多」刷新（sst/opencode#31073，官方未修复）
- **moa-loop MCP 控制面**：新增 `mcp/moa-loop/server.js`（零依赖 Node stdio MCP server），暴露 8 个工具——`moa_state_read`/`moa_roadmap_add`/`moa_roadmap_update`/`moa_blockers_add`/`moa_blockers_resolve`/`moa_footprint_append`（结构化条目：做了什么/验证/证据/负结果/下一步，负结果必填——无进展轮次必须如实记录）/`moa_heartbeat`/`moa_finish`（带校验的收官：只有全 done/blocked 且 blockers 空才置 `finished=true`）——执行 agent 通过工具维护状态机而非直接改文件；已在 `opencode.json` 注册 `mcp.moa-loop` 并配 `moa-loop_*: allow` 权限（另加只读 `grep`/`glob`/`list: allow`），保证无人值守轮次不会因权限询问挂起
- **状态协议**：state.json（goal/phase/roadmap/blockers/finished）为唯一事实源；足迹.md 为 append-only 历史；受阻任务进 blockers 挂起并换任务继续；`phase=waiting_user` 时轮间隔拉长到 30 分钟，用户改状态文件后自动恢复

### 新增文件

- `.moa/longloop/state.template.json`、`.moa/longloop/足迹模板.md`（模板入库；运行时产物已加入 .gitignore）
- `docs/长程自完善.md`、`docs/LongLoop.md`（快速开始、协议、节奏与成本、FAQ）

</details>
---


## v0.0.18（2026-08-01）

<details open>
<summary>🇬🇧 English</summary>

Enable one level of subagent nesting for evidence gathering; sync docs.

### Config

- **subagent_depth**: Set to `2` — opens one level of agent → tool-handler nesting (opinion layer / flagship QC evidence gathering); tool-handler itself denies task, so depth 3 stays unreachable (no recursion)

### Docs

- **README-details**: Rewrote "Task nesting defense" to match reality (12 agents `task: deny`; 8 opinion-layer agents + flagship QC authorize `task: {工具人: allow}`; depth capped at 2, unreachable at 3); updated security table row
- **Deployment manuals**: Synced `subagent_depth: 2` and `reserved: 15000` into Block 5 (opencode.json) of `opencode-moa.md` / `opencode-moa.en.md`

</details>

<details>
<summary>🇨🇳 中文</summary>

放行一层 subagent 嵌套用于取证；同步文档。

### 配置

- **subagent_depth**：设为 `2`——放行 意见层/旗舰·质检 → 工具人 一层取证嵌套；工具人自身拒绝 task，深度 3 不可达（无递归）

### 文档

- **README-details**：重写「Task 嵌套防御」为真实现状（12 个 agent `task: deny`；意见层 8 个 + 旗舰·质检授权 `task: {工具人: allow}`；深度限 2、3 不可达）；同步安全表对应行
- **部署手册**：`opencode-moa.md` / `opencode-moa.en.md` 的 Block 5（opencode.json）同步 `subagent_depth: 2` 与 `reserved: 15000`

</details>

---

## v0.0.17（2026-08-01）

<details open>
<summary>🇬🇧 English</summary>

Model gradient rework: GLM-5.2 retired, replaced by DeepSeek V4 Flash.

### Model gradient

- **GLM-5.2 retired**: 旗舰·规划 (flag-plan) and 前端·总工 (fe-lead) switched to `deepseek-v4-flash` with `reasoningEffort: max`
- **Effort bump**: 旗舰·实现 (flag-impl) `high`→`max`; 中级·创意 (mid-creative) and 前端·逻辑 (fe-logic) `medium`→`high`
- **Matrix update**: `deepseek-v4-flash` now supports only `high`/`max` (everything else 400, since 0731)

### Config

- **Whitelist**: Added `kimi-k2.6` and `kimi-k3` to the opencode-go provider model whitelist (system opencode.json, install.sh, install.ps1)

### Agents

- **门童路由员 renamed to 门童** (concierge-router): `reasoningEffort` `medium`→`high`, dropped `max_tokens`, added `todowrite: allow`
- **Task whitelist**: 旗舰·实现 (flag-impl) → 旗舰·执行 (flag-exec)
- **Tool constraints**: Simplified to JSON three-key format (`description`/`prompt`/`subagent_type`), added `## Parallel Rules` (independent tasks only, conflicts serialize)
- **Trimmed**: Removed Swift Parallel / Parallel Scheduling sections
- **Runtime files**: Added `.moa/` working files (界线.json, 足迹模板.md, 拦路虎模板.md)

### Agents (rename)

- **Renamed**: 视觉翻译官→视觉翻译 (vis-translator), 残差提取者→残差提取 (residual-extractor), 置信度评估者→置信度评估 (confidence-eval) — full-repo sync (router whitelist, opencode.json, installers, README ×7, docs, tests)
- **Terminology**: 实现层→执行层 (router output protocol, .moa/界线.json)
- **Execution split-parallel**: 旗舰·执行 splits oversized tasks (steps >8) via `---拆分请求---`; 门童 dispatches independent subtasks in parallel with per-subtask footprint `.moa/足迹-子N.md`, serializes dependencies

</details>

<details>
<summary>🇨🇳 中文</summary>

模型梯度重梳理：GLM-5.2 退役，由 DeepSeek V4 Flash 接替。

### 模型梯度

- **GLM-5.2 退役**：旗舰·规划（flag-plan）与 前端·总工（fe-lead）切换为 `deepseek-v4-flash`，`reasoningEffort: max`
- **档位提升**：旗舰·实现（flag-impl）`high`→`max`；中级·创意（mid-creative）与 前端·逻辑（fe-logic）`medium`→`high`
- **矩阵更新**：`deepseek-v4-flash` 仅支持 `high`/`max`（其余 400，0731 起）

### 配置

- **白名单**：opencode-go provider 模型白名单补充 `kimi-k2.6`、`kimi-k3`（系统 opencode.json、install.sh、install.ps1）

### Agents

- **门童路由员更名门童**（concierge-router）：`reasoningEffort` `medium`→`high`、移除 `max_tokens`、新增 `todowrite: allow`
- **任务白名单**：旗舰·实现（flag-impl）→ 旗舰·执行（flag-exec）
- **工具约束**：简化为 JSON 三键格式（`description`/`prompt`/`subagent_type`），新增「并行规则」（仅独立任务可并行，冲突串行）
- **精简**：删除「闪电侠并行」「并行调度」两节
- **运行时文件**：新增 `.moa/` 工作文件（界线.json、足迹模板.md、拦路虎模板.md）

### Agents（改名）

- **改名**：视觉翻译官→视觉翻译、残差提取者→残差提取、置信度评估者→置信度评估（全仓同步：门童白名单、opencode.json、安装双脚本、README×7、docs、测试）
- **术语统一**：实现层→执行层（门童路由输出协议、.moa/界线.json）
- **执行层拆分并行**：旗舰·执行遇任务过大（步骤>8）先拆分并输出 `---拆分请求---`；门童对无依赖子任务并行派遣旗舰·执行（子任务足迹写 `.moa/足迹-子N.md`），依赖项串行

</details>
---


## v0.0.16（2026-07-30）

<details open>
<summary>🇬🇧 English</summary>

Follow-up fixes after v0.0.15: tool constraint hardening, CI efficiency, documentation sync.

### Fix (P1)

- **Tool constraint hardening**: 门童路由员 simplified tool usage constraints from 7 lines to 1 line, added explicit ban on packaging parameters into a single value JSON, and added correct `task()` usage example. Fixes DeepSeek V4 Flash DSML parameter format compatibility.

### CI

- **CI efficiency**: Removed sync-docs + translate jobs, merged into single translate-readmes job. Fixes race condition between sync and translate.

### Config

- **opencode.json format**: Normalized indentation (2→4 spaces), removed `steps` field from 旗舰·实现 and 旗舰·质检


### Docs

- **README update**: Synced README with v0.0.15 features (auto-routing, structured output, anti-cheat)
- **Terminology fix**: Replaced 闪电侠 with swift in README.md Parallel Shortcut section for English consistency
- **English fixes**: Fixed minor English issues in README
- **i18n sync**: Auto-translated READMEs for v0.0.15 restructure

</details>

<details>
<summary>🇨🇳 中文</summary>

v0.0.15 后的跟进修复：工具约束强化、CI 效率优化、文档同步。

### 修复（P1）

- **工具约束强化**：门童路由员工具使用约束从 7 行精简为 1 行，新增禁止将参数打包成单个 value JSON，要求每个参数单独传递，并补充 `task()` 正确调用示例。解决 DeepSeek V4 Flash DSML 参数格式兼容问题。

### CI

- **CI 效率优化**：移除 sync-docs + translate 独立任务，合并为单一 translate-readmes 任务。修复同步与翻译之间的竞态条件。

### 配置

- **opencode.json 格式化**：缩进归一化（2→4空格），移除 旗舰·实现 和 旗舰·质检 的 `steps` 字段


### 文档

- **README 同步**：更新 README 匹配 v0.0.15 特性（自动路由、结构化输出、反作弊）
- **术语修复**：README.md 英文版 Parallel Shortcut 章节中 闪电侠 → swift
- **英文修复**：修正 README 英文小问题
- **i18n 同步**：自动翻译多语言 README 适配 v0.0.15 重构

</details>

---

## v0.0.15（2026-07-30）

<details open>
<summary>🇬🇧 English</summary>

MoA long-running task optimization: structured output, frozen acceptance criteria, anti-cheat mechanism, auto-routing, and contradiction/redundancy cleanup.

### New (P1)

- **Structured output format**: Opinion layer (6 agents) now outputs `---section-name---` + `---NOT---` (no metadata section); Fusion layer outputs `---融合方案---` + `---NOT---` + `---验收标准---` (full structure). Saves ~420 tokens/pipeline by removing redundant metadata sections.
- **Frozen acceptance criteria**: Fusion layer now outputs `---验收标准---` section with machine-verifiable commands and baselines. Once output, this section is frozen — only bonus items can be added later. Implemented across 旗舰·融合, 中级·融合, 融合·保底.
- **Anti-cheat mechanism**: `acceptance-template.json` v2 with hiddenCriteria (dark verification), antiCheating (baseline non-regression, forbidden actions, implementation diff check), stopLoss, and progressTracking.
- **Auto-routing in router**: 门童路由员 v4 now auto-detects task type (explore/execute) and routes accordingly. Explore tasks skip fusion/implementation layers.

### Fix (P1)

- **Permission-function contradiction**: 旗舰·质检 had `bash: deny` but described "execute verification commands" — fixed to "核对 ---自验结果--- 中的命令输出" (verify, not execute).
- **Role overlap clarification**: 置信度评估者 now explicitly states it only does plan-level review; implementation review is handled by 旗舰·质检. Reduces confusion from 5 overlapping review dimensions.
- **Missing input validation**: 中级·融合 lacked input validation/degradation logic — added N-count detection and degraded fusion rules (matching 旗舰·融合).

### Fix (P2)

- **Terminology unification**: All `NOT列表` references changed to `---NOT---` section. Removed duplicate confidence routing logic in 门童路由员.
- **Stop-loss deduplication**: 旗舰·质检 stop-loss now references 旗舰·实现's rules instead of duplicating.
- **Removed 开工回执**: All 6 pipeline agents (旗舰·融合/架构/规划/工程, 中级·融合, 融合·保底) — not needed in MoA (质检 layer handles understanding verification).

### Agent changes (12 files modified)

- Opinion layer (6): 旗舰·架构/规划/工程, 中级·工程/创意/码农 — removed `---元数据---`, added `---NOT---`
- Fusion layer (3): 旗舰·融合, 中级·融合, 融合·保底 — added `---NOT---` + `---验收标准---`, 旗舰·融合 and 融合·保底 added input validation
- Implementation layer: 旗舰·实现 — added `---实现进度---` section, NOT/frozen criteria input
- Quality: 旗舰·质检 — fixed permission-function contradiction, added NOT/frozen criteria verification
- Router: 门童路由员 v4 — added auto-routing, metadata inline, lockfile logic
- Frontend: 前端·还原/逻辑/动效 — added `---NOT---`
- Quick: 闪电侠 — added `---NOT---`
- Analysis: 置信度评估者 — added frozen criteria verification, clarified role scope

### Configuration

- `acceptance-template.json` v2: added frozen criteria, hiddenCriteria, antiCheating, stopLoss, deliveryRequirements, _relatedFiles

### Docs

- **README.md/README.zh.md**: Added v0.0.15 hot note, auto-routing section, structured output format section, anti-cheat mechanism section

</details>

<details>
<summary>🇨🇳 中文</summary>

MoA 长时任务优化：结构化输出、冻结验收标准、反作弊机制、自动路由、矛盾冗余清理。

### 新增（P1）

- **结构化输出格式**：意见层（6 个 agent）输出 `---section-name---` + `---NOT---`（无元数据节）；融合层输出 `---融合方案---` + `---NOT---` + `---验收标准---`（完整结构）。去掉冗余元数据节，每次流水线节省约 420 tokens。
- **冻结验收标准**：融合层新增 `---验收标准---` 节，含可机器判定的验收命令和基线值。输出后冻结，后续只能追加 bonus 项。覆盖旗舰·融合、中级·融合、融合·保底。
- **反作弊机制**：`acceptance-template.json` v2 含 hiddenCriteria（暗卷抽查）、antiCheating（基线不退化、禁止操作、实现 diff 检查）、stopLoss、progressTracking。
- **门童自动路由**：门童路由员 v4 新增任务类型自动检测（探索型/执行型），探索型跳过融合/实现层。

### 修复（P1）

- **权限-功能矛盾**：旗舰·质检 `bash: deny` 却描述"逐条执行验收命令" → 改为"逐条核对 ---自验结果---"。
- **角色重叠澄清**：置信度评估者明确声明仅做方案级审查，实现后审查由旗舰·质检负责。
- **输入验证缺失**：中级·融合补充输入验证/降级逻辑（与旗舰·融合一致）。

### 修复（P2）

- **术语统一**：`NOT列表` → `---NOT---` 节。门童路由员去除重复置信度路由逻辑。
- **止损去重**：旗舰·质检止损改为引用旗舰·实现的标准，不再重复。
- **移除开工回执**：6 个流水线 agent 全部删除（质检层替代）。

### Agent 变更（12 个文件）

- 意见层（6）：旗舰·架构/规划/工程、中级·工程/创意/码农 — 去掉 `---元数据---`，新增 `---NOT---`
- 融合层（3）：旗舰·融合、中级·融合、融合·保底 — 新增 `---NOT---` + `---验收标准---`，旗舰·融合和融合·保底补充输入验证
- 实现层：旗舰·实现 — 新增 `---实现进度---` 节，输入 NOT/冻结标准
- 质检：旗舰·质检 — 修复权限-功能矛盾，新增 NOT/冻结标准验证
- 路由：门童路由员 v4 — 新增自动路由、元数据内联、lockfile 逻辑
- 前端：前端·还原/逻辑/动效 — 新增 `---NOT---`
- 快任务：闪电侠 — 新增 `---NOT---`
- 分析：置信度评估者 — 新增冻结标准验证，澄清角色范围

### 配置

- `acceptance-template.json` v2：新增冻结标准、hiddenCriteria、antiCheating、stopLoss、deliveryRequirements、_relatedFiles

### 文档

- **README.md/README.zh.md**：新增 v0.0.15 热点说明、自动路由、结构化输出格式、反作弊机制章节

</details>

---

## v0.0.14（2026-07-28）

<details open>
<summary>🇬🇧 English</summary>

README CN/EN mixing cleanup, CI auto-sync + auto-translate setup (fix race condition).

### Docs

- **README.zh.md CN/EN mixing cleanup**: `skill` → `技能`, `agent frontmatter` → `agent 文件头部`, `global catch-all` → `全局兜底`. All 3 occurrences fixed.
- **README.md precondition table**: retained Chinese agent names as mapping reference.
- **T0 anchor check**: updated to expect `3 个技能` instead of `3 个 skill`.

### CI

- **Auto-sync deployment manual via CI**: `.github/workflows/ci.yml` added `sync-docs` job that runs `scripts/sync-docs.ps1` on every push (skippable via `[skip sync]` in commit message) and auto-commits `docs/*.md` changes.
- **Auto-translate READMEs via CI**: `translate` job calls `scripts/translate-readmes.ps1` using GitHub Models (free), triggered when commit message contains `README`. Uses separate minimal permissions: `models: read` (`sync-docs` doesn't need it).
- **Race condition fix**: `translate` job depends on `sync-docs` (`needs: sync-docs`), ensuring sequential execution. Both jobs add `git pull --rebase origin master` before `git push` to handle remote divergence.

</details>

<details>
<summary>🇨🇳 中文</summary>

README 中英混杂清理、CI 自动同步 + 自动翻译流水线（含竞态修复）。

### 文档

- **README.zh.md 中英混杂清理**：`skill` → `技能`、`agent frontmatter` → `agent 文件头部`、`全局 catch-all` → `全局兜底`。全部 3 处修复。
- **README.md 预条件表**：保留中文 agent 名作为映射参考。
- **T0 锚点检查**：`3 个 skill` → `3 个技能`。

### CI

- **CI 自动同步部署手册**：`.github/workflows/ci.yml` 新增 `sync-docs` job，每次 push 运行 `scripts/sync-docs.ps1`（可通过 commit message 中 `[skip sync]` 跳过），自动提交 `docs/*.md` 变更。
- **CI 自动翻译 README**：`translate` job 通过 GitHub Models（免费）调用 `scripts/translate-readmes.ps1`，当 commit message 含 `README` 时触发。采用独立最小权限声明：`models: read`（`sync-docs` 不声明此权限）。
- **竞态修复**：`translate` job 依赖 `sync-docs`（`needs: sync-docs`），确保串行执行。两 job 均在 `git push` 前加 `git pull --rebase origin master` 处理远端偏离。

</details>

---

## v0.0.13（2026-07-27）

<details open>
<summary>🇬🇧 English</summary>

Add `task: deny` to tool-handler agents to prevent recursive subagent nesting (fix + doc sync).

### Fix (P1)

- **`task: deny` on tool-handler agents**: 工具人.md and 工具人-mimo.md now block the `task` tool permission. Previously, these tool-layer agents could call `task(@工具人)` again while already running as subagents, causing recursive nesting that hit the subagent depth limit. The global `permission.task` allowed `工具人` for all agents, and the agent files only denied `edit`/`bash`. Adding `task: deny` prevents any task call from within a tool-handler subagent session.

### Docs

- `docs/opencode-moa.md` / `docs/opencode-moa.en.md`: synced the `task: deny` change in both tool-handler agent definitions; updated T0 verification script `task:` count from 9→11 (门童 + 2 tool-handlers + 8 opinion layers); bumped doc version v0.0.9→v0.0.13.

### Fix (P2)

- **Data inlining contract**: 门童路由员.md now enforces inline-data passing — upstream outputs are embedded directly in `task()` descriptions instead of relying on child agents to self-fetch via `task(@工具人)`. Affects all pipeline chains: 中级 chain (tool→3 opinions→fusion), 旗舰 chain (→residual→fusion→quality→implementation), 前端 chain (→logic/motion→lead). Added inline marker protocol (`【内联材料包开始】...【内联材料包结束】`) and token budgets (material ≤4K, opinions ≤2K each, fusion ≤3K). 门童 prompt slimmed from 190→~85 lines (removed redundant complexity matrix, VOC, stage-id mapping docs, compressed 闪电侠 parallel channel).
- **9 opinion agents**: data source logic unified — priority 1: inlined material, priority 2: direct reasoning (no file reads), priority 3: `task(@工具人)` fallback (environment-dependent).
- **工具人.md**: added token budget note (≤4K tokens, key excerpts only).

### Fix (P2)

- **Defense-in-depth `task: deny`**: 11 more agents received `task: deny` in YAML to prevent unintended nested `task()` calls. High-risk: 闪电侠 (edit/bash allow), 旗舰·实现 (edit/bash allow), 前端·还原 (edit/bash allow). Low-risk: 视觉翻译官, 残差提取者, 置信度评估者, 旗舰·融合, 中级·融合, 旗舰·质检, 前端·总工, 融合·保底 (all already edit/bash/read denied). T0 task: count updated 11→22.
- **门童 inline mapping fixes**: split `→旗舰·融合/中级·融合` into separate lines (中级·融合 no residual report); split `→旗舰·质检` into first call (fusion plan) and second call (code + fusion plan).

</details>

<details>
<summary>🇨🇳 中文</summary>

工具人 agent 补 `task: deny`，阻止递归子 agent 嵌套（修复 + 文档同步）。

### 修复（P1）

- **工具人 agent 加 `task: deny`**：`工具人.md` 和 `工具人-mimo.md` 新增 `task: deny` 权限。此前这些工具层 agent 在被门童以子 agent 调用运行时，仍可通过 `task(@工具人)` 再次调用自身，导致递归嵌套触及子 agent 深度上限。全局 `permission.task` 允许所有 agent 调 `工具人`，且 agent 文件只限制了 `edit`/`bash`。补上 `task: deny` 后，工具人子 agent 会话内不能再发起任何 task 调用。

### 文档

- `docs/opencode-moa.md` / `docs/opencode-moa.en.md`：同步两份部署手册的工具人 `task: deny` 变更；更新 T0 验证脚本的 `task:` 检查计数 9→11（门童 + 2 工具人 + 8 意见层）；文档版本 v0.0.9→v0.0.13。

### 修复（P2）

- **数据内联契约**：门童路由员.md 新增数据内联规则，上游产出直接嵌入 task() prompt，不再依赖子 agent 自读文件。覆盖全部流水线：中级链、旗舰链、前端链。新增内联标记协议（`【内联材料包开始】...【内联材料包结束】`）和 Token 预算（材料包 ≤4K、意见 ≤2K/份、融合 ≤3K）。门童 prompt 从 190 行精简至 ~85 行（砍掉复杂度矩阵、VOC、阶段映射文档、压缩闪电侠并行通道）。
- **9 个意见层 agent**：数据来源逻辑统一为三级优先级——内联材料优先，无材料时纯逻辑推演，task(@工具人) 降级为备选依赖路径。
- **工具人.md**：新增 Token 预算说明（≤4K tokens，仅关键片段）。

### 修复（P3）

- **纵深防御 `task: deny`**：再为 11 个 agent 的 YAML 添加 `task: deny` 防止嵌套调用。高风险：闪电侠（edit/bash allow）、旗舰·实现（edit/bash allow）、前端·还原（edit/bash allow）。低风险：视觉翻译官、残差提取者、置信度评估者、旗舰·融合、中级·融合、旗舰·质检、前端·总工、融合·保底（均已 edit/bash/read deny）。T0 task: 计数 11→22。
- **门童内联映射修复**：`→旗舰·融合/中级·融合` 拆为独立两行（中级·融合无残差报告）；`→旗舰·质检` 拆为首次调用（融合方案）和二次调用（代码+融合方案）。

</details>

---

## v0.0.12（2026-07-24）

<details open>
<summary>🇬🇧 English</summary>

Opinion-layer fault tolerance (empty-result detection, single retry, degraded fusion for partial inputs), visual translator fallback second-role, declarative agent preconditions, pipeline stage visualization, unified progress reporting, and 闪电侠 priority parallel shortcut.

### New (P1)

- Opinion-layer fault tolerance: empty-result detection, single retry, and degraded fusion for partial inputs. Prevents pipeline stalls when one of 3 parallel opinion agents fails or returns empty.
- Visual translator fallback second-role: when no screenshots, decomposes error logs, ASCII diagrams, long documents, and ambiguous user intent — distinct from tool-handler's raw I/O.
- Declarative agent preconditions: each agent declares activation conditions in `precondition` metadata, replacing hardcoded routing rules. Router reads preconditions instead of encoding conditional logic inline.
- Pipeline stage visualization: routing decisions output stage identifiers (`工具层|意见层|融合层|实现层`), mapping to user-facing pipeline phases.
- Unified progress reporting: both success and failure paths follow `[Pipeline] mode=... stage=... status=...` format with five statuses (`idle|in_progress|complete|degraded|stuck`). Agent names never exposed.
- 闪电侠 priority parallel shortcut: when the main pipeline is executing, 闪电侠 can be dispatched in parallel for independent simple subtasks (e.g., searching TODOs while architecture plans are being designed). Limited scope: same-dependency and opinion-fusion tasks excluded.
- 残差提取者 supports partial inputs (marks missing perspectives, adjusts consensus coverage denominator to N/M).
- 旗舰·融合 supports degraded fusion (2/3 inputs: skip missing perspective, fuse available ones; 1/3 input: pass-through with confidence penalty).
- 门童路由员 added result validation step, `[Partial] N/3 inputs` labeling, and precondition-based activation. README.md / README.zh.md updated with new sections.

### Fix (P1)

- Pipeline no longer stalls (STUCK) when a single opinion agent fails — degraded mode keeps the pipeline moving.
- 融合·保底 now also covers opinion-layer partial failure cases.
- 视觉翻译官 no longer idles when there's no screenshot — provides value through content decomposition.

### Model (P1)

- `flag-fuse` (旗舰·融合) model changed `qwen3.7-max` → `kimi-k3` (2.8T params, 1M context)
- README model table + intro updated; OpenCode Go quota 2x from 7/24 (140 → 280 / 5h)

### Fix (P1)

- `opencode.json` agent overrides: changed `"task": "allow"` to `"task": { "工具人": "allow", "视觉翻译官": "allow" }` for 8 opinion-layer agents. Previously the unrestricted `"task": "allow"` overrode each agent file's restricted task allowlist, allowing opinion agents to call any agent (e.g., bypass pipeline to `task(@旗舰·实现)`). Now permission layer matches the intended design — opinion agents can only reach tool-layer agents for context gathering.
- deploy doc (`docs/opencode-moa.md`) synced to match.

### Docs

- Added `scripts/sync-docs.ps1` — auto-syncs agent YAML frontmatter, `permission.task`, and agent counts from `.opencode/agents/*.md` / `opencode.json` into deploy docs (`docs/opencode-moa.md`).
</details>

---

<details>
<summary>🇨🇳 中文</summary>

意见层容错（空结果检测、单次重试、部分输入降级融合）、视觉翻译官降级第二职责、声明式 Agent 预条件、流水线阶段可视化、统一进度报告格式、闪电侠优先并行快捷通道。

### 新增（P1）

- 意见层容错：空结果检测、单次重试、部分输入降级融合。当3条并行意见链中任意一条返回空或超时时，流水线不再卡死，而是以降级模式继续。
- 视觉翻译官降级第二职责：无截图时解构错误日志、ASCII 图、长文档和含糊用户输入，与工具人的原始 I/O 形成能力互补。
- 声明式 Agent 预条件：每个 Agent 在 YAML frontmatter 的 `precondition` 元数据中声明激活条件，替代硬编码路由规则。路由器读取 preconditions 而非编码条件激活逻辑。
- 流水线阶段可视化：路由决策输出阶段标识（`工具层|意见层|融合层|实现层`），对应用户可理解的流水线阶段。
- 统一进度报告格式：成功与失败路径均遵循 `[Pipeline] mode=... stage=... status=...` 格式。五种状态（`idle|in_progress|complete|degraded|stuck`）让用户无论流水线成功还是失败，都能以相同格式理解当前状态。不暴露内部 Agent 名。
- 闪电侠优先并行快捷通道：主流水线执行期间，闪电侠可并行处理独立的简单子任务（如架构方案设计中顺便搜索 TODO）。限定范围：与主流水线有依赖关系或参与意见融合的任务除外。
- 残差提取者支持部分输入（标记缺失视角，共识覆盖率分母调整为 N/M）。
- 旗舰·融合支持降级融合（2/3 输入：跳过缺失视角，融合可用方案；1/3 输入：直通并施加置信度惩罚）。
- 门童路由员新增结果校验步骤、`[Partial] N/3 inputs` 标注、基于 precondition 的条件激活。README.md / README.zh.md 新增章节。

### 修复（P1）

- 单条意见代理失败时流水线不再卡死（STUCK），降级模式保持流程继续。
- 融合·保底现在也覆盖意见层部分失败场景。
- 视觉翻译官在没有截图时不再闲置，而是通过内容解构持续提供价值。

### 模型（P1）

- `flag-fuse`（旗舰·融合）模型由 `qwen3.7-max` 改为 `kimi-k3`（2.8T 参数，1M 上下文）
- README 模型表与介绍同步更新；OpenCode Go 额度 7/24 起翻倍（140 → 280 / 5h）

### 修复（P1）

- `opencode.json` agent 覆盖段：8 个意见层 agent 的 `"task": "allow"` 改为 `"task": { "工具人": "allow", "视觉翻译官": "allow" }`。原无限制的 `"task": "allow"` 会覆盖每个 agent 文件的 task 白名单，使意见层 agent 可调任意 agent（如绕过 pipeline 直接 `task(@旗舰·实现)`）。修复后权限层与设计意图一致——意见层 agent 只能调工具层 agent。
- 部署文档（`docs/opencode-moa.md`）同步更新。

### 文档

- 新增 `scripts/sync-docs.ps1` — 从 `.opencode/agents/*.md` / `opencode.json` 自动同步 agent YAML frontmatter、`permission.task`、agent 计数到部署手册（`docs/opencode-moa.md`）。
</details>

---

## v0.0.11（2026-07-17）

<details open>
<summary>🇬🇧 English</summary>

Consistency & verification hardening (no agent/model changes).

### Docs (P1)

- README.md / README.zh.md: added conditional phrasing to the "~90% cost saving" claim — savings are real vs all-flagship baseline but depend on task mix; existing "80/18/2 is design ratio, not measured" caveat preserved.

### Fix (P1)

- `install.ps1` / `install.sh`: verification no longer hard-codes agent/command/skill counts (22/5/3); now reports the actual dynamic counts, so adding agents won't cause false failures.

### Tests (P1)

- `T0-static-verify.ps1`: fixed a PowerShell parse error (`AGENT_COUNT\" -eq 19`); made skill count dynamic; added README core-fact anchor checks for `README.md` (22 agents · 5 commands · 3 skills) and `README.zh.md` (22 个 agent · 5 个命令 · 3 个 skill). Now `PASS: 48 FAIL: 0`.

### Chore (P2)

- Added `docs/benchmark/` skeleton (task set B01–B15 + YAML template) to gather real-task evidence for cost/quality claims.

### Chore (P2)

- `TRANSLATION.md`: promoted to "Translation Governance" — source-of-truth rules for multilingual docs, now states 3 core skills.
- `docs/opengraph.png` / `docs/opengraph-zh.png`: optimized (smaller byte size), same content.

</details>

<details>
<summary>🇨🇳 中文</summary>

一致性与验证加固（无 agent / 模型变更）。

### 文档 (P1)

- README.md / README.zh.md：为「~90% 成本节省」补充条件限定——对比全程旗舰基线属实，但实际取决于任务结构；保留既有「80/18/2 为设计比例非实测」说明。

### 修复 (P1)

- `install.ps1` / `install.sh`：验证不再硬编码 agent/命令/skill 数量（22/5/3），改为报告实际动态计数，新增 agent 不再导致误报失败。

### 测试 (P1)

- `T0-static-verify.ps1`：修复 PowerShell 语法错误（`AGENT_COUNT\" -eq 19`）；skill 计数改为动态；新增 README 核心事实锚点检查（英文 `22 agents · 5 commands · 3 skills`、中文 `22 个 agent · 5 个命令 · 3 个 skill`）。现 `PASS: 48 FAIL: 0`。

### 杂项 (P2)

- 新增 `docs/benchmark/` 骨架（任务集 B01–B15 + YAML 模板），用于收集真实任务的成本/质量证据。

### 杂项 (P2)

- `TRANSLATION.md`：升级为「翻译治理规范」——多语言文档的 source-of-truth 规则，现写明 3 个 core skills。
- `docs/opengraph.png` / `docs/opengraph-zh.png`：优化（体积变小），内容不变。

</details>

---

## v0.0.9（2026-07-15）

<details open>
<summary>🇬🇧 English</summary>

MoA 2.0: Residual-enhanced fusion + confidence routing + 22 agents.

### New agents (+2)

- ``残差提取者`` (Flash): analyzes divergence between 3 parallel plans; triggers only when consensus < 95%. Enriches fusion with structured difference data.
- ``置信度评估者`` (DS Pro): evaluates fusion output across 4 dimensions (hallucination, requirement alignment, spec conflict, feasibility), returns a 0–100 confidence score.

### Fusion layer overhaul (residual-enhanced)

- **旗舰·融合** (Qwen3.7 Max, 16384 tokens): upgraded to 3-stage fusion — consensus identification → residual analysis → integration. Includes a "fast path" that skips residual when consensus ≥ 95%.
- **中级·融合** (Kimi, 16384 tokens): 2-stage simplified fusion (consensus + residual → output).
- **前端·总工** (GLM-5.2, 16384 tokens): adds confidence scoring dimension to frontend plan selection.
- **融合·保底** (DS V4 Pro, 16384 tokens): generic fallback fusion agent that inherits the residual-enhanced fusion flow. Triggered automatically when any primary fusion agent fails.
- All 3 fusion agents now have ``hidden: true`` (not shown in @ menu).

### Quality assurance upgrade

- **旗舰·质检** (DS Pro, 16384 tokens): expanded to dual-role — plan review (with confidence assessment) AND code acceptance. Adds "learning records" (logs typical problem tags after each review).

### Router upgrade

- **门童路由员** (Flash): added confidence estimation (4 dimensions: clarity, familiarity, context sufficiency, risk level) and VOC (Value of Computation) escalation rules. Expanded task whitelist to include the 2 new agents.

### Token limit fixes

- All production-layer agents bumped from 8192 → 16384 max_tokens (旗舰·实现, 旗舰·质检, 旗舰·融合, 旗舰·架构, 旗舰·规划, 旗舰·工程, 中级·工程, 中级·创意, 中级·码农, 中级·融合, 前端·总工, 前端·逻辑, 前端·动效, 融合·保底).
- Frontend·还原 bumped from 8192 → 16384; added ``hidden: true``.
- Analysis-layer agents (残差提取者, 置信度评估者): 4096 max_tokens.
- Tool-layer agents remain at 2048 (cost optimization).

### Command updates

- ``/moa-flagship``: reflects new flow (残差提取者 + 质检方案审查).
- ``/moa-medium``: reflects new flow (残差提取者 + 可选质检).
- ``/moa-quick``: marked as deprecated/equivalent to "small task" shortcut.

### Skill updates

- ``architecture-moa/SKILL.md``: reflects new flow (残差提取者 + 质检方案审查).

### Documentation fixes

- Added full multilingual README entry points for Japanese, Korean, Spanish, French, and German, and audited section structure, code fences, technical identifiers, and cross-language residue.
- Updated README language navigation to point to complete localized README files instead of an inline comparison table.
- Added translation governance in `docs/TRANSLATION.md` to define source-of-truth files, terminology, synchronization rules, and PR checklist.
- Fixed install-script documentation/validation drift: current release assets are 22 agents, 5 commands, and 3 core skills; install scripts and T0 now guard against stale 19-agent wording.

- README: agent count updated 19 → 22 (header, deploy section, FAQ).
- README: clarified "MCP permission isolation" — noted it refers to agent-level ``read: deny`` / ``bash: deny``, not actual MCP server isolation (no MCP servers are configured).
- README: 80/18/2 ratio annotated as "designed call volume distribution, not measured cost proportion".
- T0 test script: updated to expect 22 agents, correct model assignments, 22 reasoningEffort entries.

### Abandoned items (intentionally not done)

- **P0-4: Clean up invalid bash allows in opencode.json** — The ``grep/ls/cat allow`` entries on ``bash: deny`` agents are noise but harmless; they're still useful for ``bash: ask`` agents.
- **P0-5: Unify 4 fusion agent prompts** — Different input sources make unified prompts counterproductive; separate prompts allow fine-tuning per chain.
- **P1-3: Deduplicate 3-document set (README + 2 manuals)** — Each doc serves a different purpose (quick-start guide vs AI installer vs English installer); cross-referencing would increase maintenance burden.

### Verification

- T0 static verification: 44/44 PASS (previously 40/40 at v0.0.8, +4 new checks for new agents/models).

</details>

<details>
<summary>🇨🇳 中文</summary>

MoA 2.0：残差增强融合 + 置信度路由 + 22 个 agent。

### 新增 agent（+2）

- ``残差提取者`` (Flash)：分析 3 份并行方案的差异；仅在共识覆盖率 < 95% 时触发，为融合层提供结构化差异数据。
- ``置信度评估者`` (DS Pro)：从 4 个维度评估融合输出（幻觉检测、要求对齐、规范冲突、可行性），返回 0–100 置信度评分。

### 融合层重构（残差增强）

- **旗舰·融合** (Qwen3.7 Max, 16384 token)：升级为三阶段融合 — 共识识别 → 残差分析 → 整合。含「快速通道」：共识 ≥ 95% 时跳过残差分析。
- **中级·融合** (Kimi, 16384 token)：两阶段简化融合（共识 + 残差 → 输出）。
- **前端·总工** (GLM-5.2, 16384 token)：新增置信度评分维度。
- **融合·保底** (DS V4 Pro, 16384 token)：通用保底融合 agent，继承残差增强融合流程。任一主融合 agent 失败时自动触发。
- 3 个融合 agent 均设 ``hidden: true``（不在 @ 菜单显示）。

### 质检升级

- **旗舰·质检** (DS Pro, 16384 token)：扩展为双重职责 — 方案审查（含置信度评估）+ 代码验收。新增「学习记录」（每次审查后记录典型问题标签）。

### 路由升级

- **门童路由员** (Flash)：新增置信度估计（4 维度：需求清晰度、技术熟悉度、上下文充分性、风险等级）和 VOC（计算价值）升级规则。task 白名单扩展至包含 2 个新 agent。

### Token 上限修复

- 所有产出层 agent 从 8192 → 16384 max_tokens（旗舰·实现/质检/融合/架构/规划/工程，中级·工程/创意/码农/融合，前端·总工/逻辑/动效，融合·保底）。
- 前端·还原 从 8192 → 16384；添加 ``hidden: true``。
- 分析层 agent（残差提取者、置信度评估者）：4096 max_tokens。
- 工具层 agent 保持 2048（成本优化）。

### 命令文件更新

- ``/moa-flagship``：反映新流程（残差提取者 + 质检方案审查）。
- ``/moa-medium``：反映新流程（残差提取者 + 可选质检）。
- ``/moa-quick``：标记为废弃/等价于「小任务」快捷方式。

### Skill 更新

- ``architecture-moa/SKILL.md``：反映新流程（残差提取者 + 质检方案审查）。

### 文档修正

- 新增日语、韩语、西班牙语、法语、德语完整 README 入口，并审计章节结构、代码块、技术标识与跨语言残留。
- 更新 README 语言导航，指向完整本地化 README 文件，不再使用正文内的多语言对照摘要。
- 扩展 `docs/TRANSLATION.md` 为翻译治理规范，明确事实源、术语表、同步规则与 PR checklist。
- 修复安装脚本文档/验证口径漂移：当前发布资产为 22 个 agents、5 个 commands、3 个核心 skills；安装脚本与 T0 现在会防止 19-agent 旧文案回归。

- README：agent 计数 19 → 22（头部、部署节、FAQ）。
- README：澄清「MCP 权限隔离」— 实际指 agent 级别的 ``read: deny`` / ``bash: deny``，并非真实 MCP 服务器隔离（项目未配置 MCP 服务器）。
- README：80/18/2 比例标注为「设计调用量占比，非实测成本占比」。
- T0 测试脚本：更新为期望 22 个 agent、正确的模型分配、22 个 reasoningEffort。

### 放弃项（有意不做）

- **P0-4: 清理 opencode.json 中无效的 bash allow** — 对 ``bash: deny`` agent 无效但对 ``bash: ask`` agent 仍有用，保留无害。
- **P0-5: 统一 4 个融合 agent 提示词** — 输入来源不同，统一反而失去针对性。
- **P1-3: 三件套文档去重** — README/部署手册/英文手册各有定位，改为互相引用增加维护负担。

### 验证

- T0 静态验证：44/44 PASS（v0.0.8 时为 40/40，新增 4 项对新 agent/模型的检查）。

</details>

---

## v0.0.8（2026-07-11）

<details open>
<summary>🇬🇧 English</summary>

Deploy-deviation fixes and 信达雅 (faithful / expressive / elegant) wrap-up across both language manuals.

- `docs/opencode-moa.en.md` moved from `docs/en/` to `docs/`; README download link updated.
- Both manuals: fixed two deploy-blocking bugs — command file `moa-Medium.md` → `moa-medium.md` (case-sensitivity on Linux/WSL); Provider key handling now explicitly creates `.opencode/local/opencode-go.key` and references it via `{file:}` (was ambiguous → silent 401 on all 19 agents).
- Both manuals: unified router name (EN `doorman` → `concierge-router`); added a "Customization" note — agent names and `model` assignments are not hard-bound and can be swapped freely, with a warning that renaming an agent must sync the `task:` whitelist, `permission.task`, and all cross-agent `@`/`task` calls.
- READMEs (EN/ZH): 信达雅 fixes — qualified "~90%" savings (vs all-flagship baseline); unified `concierge-router` naming; fixed free-model name (`Big Pickle` → `North Mini Code Free`); fixed ZH typo (`hero 的` → `这里说的`).
- Doc footer version v0.0.6 → v0.0.8 in both manuals.

</details>

<details>
<summary>🇨🇳 中文</summary>

部署偏差修复与信达雅收口（两份语言手册）。

- `docs/en/opencode-moa.en.md` → `docs/opencode-moa.en.md`（移出 `docs/en/`）；README 下载链接同步。
- 两份手册修复两个部署阻断 bug：命令文件 `moa-Medium.md` → `moa-medium.md`（Linux/WSL 大小写敏感）；密钥落盘改为显式创建 `.opencode/local/opencode-go.key` 并经 `{file:}` 引用（原表述歧义 → 全 19 agent 静默 401）。
- 两份手册统一路由名（英文 `doorman` → `concierge-router`）；新增「自定义」备注——agent 名称与 `model` 不捆绑死、可自由替换，并提醒改名须同步 `task:` 白名单、`permission.task` 与跨 agent 调用。
- 中英文 README 信达雅修正：限定「省 90%」（对比全程旗舰基线）；统一 `concierge-router` 命名；修正免费模型名（`Big Pickle` → `North Mini Code Free`）；修正中文错别字（`hero 的` → `这里说的`）。
- 两份手册文档页脚版本 v0.0.6 → v0.0.8。

</details>

---

## v0.0.7（2026-07-11）

<details open>
<summary>🇬🇧 English</summary>

Cross-platform keybindings and version-floor consistency wrap-up (extension of the v0.0.6 doc fixes, covering code / config / agent files not yet aligned).

- `.opencode/skills/opencode-moa/SKILL.md`: env-check version floor `>= 1.1.1` → `>= 1.3.4`; deploy-success check "`Ctrl+.` to switch agent" → cross-platform "`Tab` cycle (Windows desktop also `Ctrl+.`)"; verify expectation "41 PASS" → "all PASS / FAIL=0 (with system-level key, WARN also counts as pass)"; removed the no-upload entry for the no-longer-generated `user_config.json`.
- `install.sh` / `install.ps1`: post-install keybinding hint changed from hardcoded `Ctrl+.` to cross-platform "`Tab` (Windows desktop also `Ctrl+.`)".
- `.opencode/agents/concierge-router.md`: free-model switch hint `Ctrl+.` (actually the agent key, conflicting with the keybinding convention) → `/models` and pick the Free tag (Windows desktop `Ctrl+'`); plan-agent switch `Ctrl+.` → cross-platform "`Tab` (Windows desktop `Ctrl+.`)".
- `.github/ISSUE_TEMPLATE/bug-report.yml`: version placeholder `1.1.1` → `1.3.4`.

</details>

<details>
<summary>🇨🇳 中文</summary>

跨平台键位与版本门槛一致性收口（v0.0.6 文档修正的延伸，覆盖尚未对齐的代码 / 配置 / agent 文件）。

- `.opencode/skills/opencode-moa/SKILL.md`：环境检查版本门槛 `>= 1.1.1` → `>= 1.3.4`；部署成功判定「`Ctrl+.` 切 agent」→ 跨平台「`Tab` 循环（Win 桌面端亦可用 `Ctrl+.`）」；验证预期「41 PASS」→「全部 PASS / FAIL=0（系统级 key 时 WARN 也算过）」；「不上传」清单移除已不生成的 `user_config.json`。
- `install.sh` / `install.ps1`：安装完成提示的切换键由写死的 `Ctrl+.` 改为跨平台「`Tab`（Win 桌面端亦可用 `Ctrl+.`）」。
- `.opencode/agents/concierge-router.md`：免费模型切换指引 `Ctrl+.`（实为 agent 键，与键位约定冲突）→ `/models` 选 Free 标签（Win 桌面端 `Ctrl+'`）；plan agent 切换 `Ctrl+.` → 跨平台「`Tab`（Win 桌面端 `Ctrl+.`）」。
- `.github/ISSUE_TEMPLATE/bug-report.yml`：版本占位符 `1.1.1` → `1.3.4`。

</details>

---

## v0.0.6（2026-07-11）

<details open>
<summary>🇬🇧 English</summary>

This release = manual `forceReasoning` premise correction + i18n completion (en promoted from skeleton to full) + README rework.

### Correct the manual's wrong premise that "custom provider must add `forceReasoning: true`"

#### Background

The v0.0.5 manual stated: "opencode ≥ 1.3.4, `@ai-sdk/openai-compatible` providers no longer pass reasoning params by default; you must add `forceReasoning: true`, otherwise the matrix silently fails." Per OpenCode issue #20815, that premise is false.

#### Correction (based on issue #20815 testing)

- The v1.3.4 reasoning passthrough regression **only affects custom providers using `"npm": "@ai-sdk/openai"`** (AI SDK v6 validates against a "known reasoning model list"; if not in the list it silently drops `reasoningEffort`).
- The same issue confirms **`@ai-sdk/openai-compatible` is unaffected** — `reasoningEffort` is correctly passed through as `reasoning_effort`.
- `forceReasoning` is a switch to bypass the list validation for `@ai-sdk/openai`; our provider uses `openai-compatible`, so it **should not (and does not need to) be added** (adding it is a no-op and misleading). Only when you change `npm` to `@ai-sdk/openai` (e.g. to use the responses API) should you add `forceReasoning: true` in `options`.

#### Changes

- `docs/opencode-moa.md`: Provider config warning, example JSON (remove `forceReasoning` line), matrix prereq, troubleshooting "reasoning intensity unchanged" row, version note, and footer all corrected to the SDK-distinction wording; doc version v0.0.5 → v0.0.6.
- Kept consistent with the existing provider blocks in install.ps1 / install.sh (which never had `forceReasoning`).

#### Empirical evidence

v0.0.4 already recorded `reasoning_effort` rising from medium→max gave reasoning tokens 359→536, proving passthrough works natively on `openai-compatible`, consistent with the issue conclusion.

### i18n completion (en promoted from skeleton to full)

- Added `README.md` (English homepage): a full English version aligned with the Chinese README (`README.zh.md`).
- `docs/en/opencode-moa.en.md`: promoted from ~skeleton to a full English version section-by-section matching the Chinese manual (Provider config, matrix, troubleshooting, FAQ, etc.); version synced to v0.0.6.
- `docs/TRANSLATION.md`: zh/en bilingual status flipped from "🚧 skeleton (to translate)" to "✅ complete".

### README rework

- Restructured the deploy prerequisites table and the system-level key-path warning: added a "read before deploy: don't misplace the key path" alert box (project-level self-contained vs system-level shared, pick one; pin `%USERPROFILE%\.config\opencode` not `%APPDATA%\opencode`).
- Moved Q&A from the middle of the body to a unified "FAQ" at the end, and fixed several cross-references (e.g. "can't see the doorman", "where are free models" now point to the right sections).
- Added a "why ~90% cheaper" cost breakdown: weighted by call volume (tool layer 80% / opinion layer 18% / fusion layer 2%) estimates effective output price ≈ $0.69/1M, ~90% cheaper than the flagship baseline, ~80% cheaper than a single mid-tier.
- hero / architecture diagram model names updated to concrete versions (e.g. `Qwen3.7 Max`, `MiniMax M3`), aligned with the cost table; unified `Qwen3.7Max`/`Qwen3.7Plus` to the spaced spelling across the doc.

### Other

- Deleted `docs/PLAN-moa-hardening.md` (plan consolidated into per-version notes) and removed v0.0.5's reference to it.
- Keybinding wording changed to cross-platform: agent switching unified to `Tab` cycle (or `Ctrl+x a` to open the agent list); free models via `/models` and pick the `Free` tag; your tested Windows desktop shortcuts `Ctrl+.` (switch agent) / `Ctrl+'` (switch free model) kept as "Windows desktop" annotations. Fixed the earlier bug of hardcoding these two keys, which conflicted with the official defaults (`Tab`/`/models`/`Ctrl+t`; and `Ctrl+.` is officially input redo, no `Ctrl+'` binding) — covering `README.md` (EN) / `README.zh.md` (ZH) / `docs/opencode-moa.md` / `docs/en/opencode-moa.en.md` everywhere relevant.
- Added a cross-platform warning: do not manually switch "variant / reasoning tier" in the TUI — OpenCode's variant selection overrides the agent's `reasoningEffort` and writes to the model-selection cache (`~/.local/state/opencode/model.json` on Linux/macOS, `%USERPROFILE%\.local\state\opencode\model.json` on Windows); it persists after restart and is cross-platform consistent, silently overriding this plan's low→xhigh matrix. Added one line each in the reasoning-matrix section and the "reasoning intensity feels unchanged" troubleshooting row of `docs/opencode-moa.md` / `docs/en/opencode-moa.en.md`.
- `/connect` command-palette key fix: Method B originally said "press `Ctrl+K` in TUI to open command palette", but the official `command_list` / command palette = `Ctrl+P`, and no `Ctrl+K` binding exists in the full official keybinds table (`Ctrl+K` in the input box is actually "delete to end of line"). Changed to "type `/connect` in TUI (or press `Ctrl+P` to open command palette)", covering `docs/opencode-moa.md` / `docs/en/opencode-moa.en.md`.

</details>

<details>
<summary>🇨🇳 中文</summary>

本期 = 手册 `forceReasoning` 前提纠正 + 多语言补全（en 由骨架升至完整）+ README 重构。

### 纠正手册「自定义 provider 必须加 `forceReasoning: true`」的错误前提

#### 背景

v0.0.5 手册写入：「opencode ≥ 1.3.4 起，`@ai-sdk/openai-compatible` provider 默认不再透传 reasoning 参数，必须加 `forceReasoning: true`，否则矩阵静默失效」。经核实 OpenCode issue #20815，该前提不成立。

#### 纠正（基于 issue #20815 实测）

- v1.3.4 的 reasoning 透传回归**只影响 `"npm": "@ai-sdk/openai"`** 的自定义 provider（AI SDK v6 起按「已知推理模型列表」校验，不在表中就吞掉 `reasoningEffort`）。
- 同一 issue 确认 **`@ai-sdk/openai-compatible` 不受影响**，`reasoningEffort` 会正确透传为 `reasoning_effort`。
- `forceReasoning` 是给 `@ai-sdk/openai` 绕过列表校验的开关；本项目 provider 用的是 `openai-compatible`，**无需也不应加**（加了是 no-op，且会误导）。仅当把 `npm` 改成 `@ai-sdk/openai`（如用 responses API）时才需在 `options` 加 `forceReasoning: true`。

#### 改动

- `docs/opencode-moa.md`：Provider 配置警告、示例 JSON（移除 `forceReasoning` 行）、矩阵前置依赖、排错表「推理强度没变」行、版本说明、页脚均更正为 SDK 区分表述；文档版本 v0.0.5 → v0.0.6。
- 与 install.ps1 / install.sh 既有 provider 块（本就无 `forceReasoning`）保持一致。

#### 实测佐证

v0.0.4 已记录 `reasoning_effort` 从 medium→max 时 reasoning tokens 359→536，证明透传在 `openai-compatible` 上原生生效，与 issue 结论一致。

### 多语言补全（en 由骨架升至完整）

- 新增英文 README（现 `README.md` 首页）：与中文 README（现 `README.zh.md`）结构对齐的完整英文版。
- `docs/en/opencode-moa.en.md`：由 ~骨架 补全为与中文手册逐节对应的完整英文版（Provider 配置、矩阵、排错表、FAQ 等），版本同步至 v0.0.6。
- `docs/TRANSLATION.md`：中 / 英双语状态由「🚧 骨架（待译）」翻为「✅ 完整」。

### README 重构

- 部署前置条件表、系统级 key 路径提示重构：新增「部署前必读：key 路径别放错」警告框（项目级自包含 vs 系统级共享二选一，钉死 `%USERPROFILE%\.config\opencode` 而非 `%APPDATA%\opencode`）。
- Q&A 段落从正文中部移到文末「常见问题」统一收口，并修正若干交叉引用（如「看不到门童」「免费模型在哪」指向对应小节）。
- 新增「为什么省 ~90%」成本拆解：按调用量加权（工具层 80% / 意见层 18% / 融合层 2%）估算有效输出单价 ≈ $0.69/1M，对比旗舰基线省 ~90%、对比单中端省 ~80%。
- hero / 架构图模型名更新为具体版本（如 `Qwen3.7 Max`、`MiniMax M3`），与成本表对齐；全文档 `Qwen3.7Max`/`Qwen3.7Plus` 统一为带空格写法。

### 其他

- 删除 `docs/PLAN-moa-hardening.md`（方案已整合进各版本变更说明），并移除 v0.0.5 对其的引用。
- 切换键说明改为跨平台写法：agent 切换统一用 `Tab` 循环（或 `Ctrl+x a` 打开 agent 列表），免费模型用 `/models` 打开模型列表选 `Free` 标签；你实测的 Windows 桌面端快捷键 `Ctrl+.`（切 agent）/ `Ctrl+'`（切免费模型）保留为「Win 桌面端」标注。修正了此前把这两个键写死、与官方默认键位（`Tab`/`/models`/`Ctrl+t`，且 `Ctrl+.` 官方为 input redo、无 `Ctrl+'` 绑定）冲突的问题，覆盖 `README.md`（英文）/ `README.zh.md`（中文）/ `docs/opencode-moa.md` / `docs/en/opencode-moa.en.md` 全部相关处。
- 新增跨平台警告：不要在 TUI 手动切「变体/推理档」——OpenCode 的变体选择会覆盖 agent 配置的 `reasoningEffort` 并写入 model 选择缓存（Linux/macOS `~/.local/state/opencode/model.json`、Windows `%USERPROFILE%\.local\state\opencode\model.json`），重启仍生效、跨平台一致，会静默顶掉本方案的 low→xhigh 矩阵。已在 `docs/opencode-moa.md` / `docs/en/opencode-moa.en.md` 的推理矩阵段与「推理强度感觉没变」排错行各补一条。
- `/connect` 命令面板键纠错：方式 B 原写「TUI 内按 `Ctrl+K` 打开命令面板」，但官方 `command_list` / 命令面板 = `Ctrl+P`，全官方 keybinds 表无 `Ctrl+K` 绑定（`Ctrl+K` 在输入框实为「删除到行尾」）。已改为「TUI 内输入 `/connect`（或按 `Ctrl+P` 打开命令面板）」，覆盖 `docs/opencode-moa.md` / `docs/en/opencode-moa.en.md`。

</details>

---

## v0.0.5（2026-07-10）

<details open>
<summary>🇬🇧 English</summary>

Audited whether opencode-moa misleads AI / users; fixed a batch of issues that cause "all 19 agents can't connect after deploy" and credential leaks.

### Critical (P0)

- **install.ps1 / install.sh non-interactive / no-key branch**: originally generated `user_config.json` and prompted the user to fill the key. But OpenCode only loads `opencode.json` and the system-level `~/.config/opencode/opencode.json`, **not `user_config.json`**, and that branch didn't inject the provider into `opencode.json` at all — after running the script, all 19 agents couldn't connect. Fixed by: **when no key, merge the `opencode-go` provider (apiKey placeholder `<YOUR_GO_API_KEY>`) directly into `opencode.json`** and prompt the user to replace the key; removed `user_config.json` generation entirely.
- **`opencode.json11` contained a plaintext Go API Key and had a wrong schema** (`llm.model/base_url/api_key` are not OpenCode format): both a leak and misleading. Deleted the workspace file; that key is considered compromised and must be rotated at opencode.ai/auth.

### High (P1)

- **T0 static test didn't validate `reasoningEffort` values**: originally only counted `=19`; an uppercase `Medium` would PASS, and re-packaging/releasing would reproduce the v0.0.3/0.0.4 400 root cause. Added a check: every `reasoningEffort` must be in the lowercase gateway enum `low/medium/high/max/xhigh/none/minimal`, otherwise FAIL.

- **reasoning matrix silently fails on opencode ≥ 1.3.4**: custom `@ai-sdk/openai-compatible` providers no longer pass reasoning params to the request body by default ([issue #20815](https://github.com/anomalyco/opencode/issues/20815)), so the `reasoningEffort` matrix was a no-op without erroring. Added `"forceReasoning": true` to the Provider config block `options`; raised the required version from ≥ 1.1.1 to **≥ 1.3.4** (reasoning passthrough fix; 1.1.1 can only run basics, matrix fails). README badge and prerequisites table synced.

- **Provider changed to a hard gate of "exists + real key" (catch empty shells)**: tested an extreme scenario — system-level `opencode.json` deleted / system dir empty / provider missing or placeholder key — deploy could still write all 19 files, yet all agents couldn't connect at runtime, and the old check only WARNed, not red. Done:
  - Block 0 added a **Provider hard gate**: after deploy, must assert that the project `opencode.json` OR system-level `~/.config/opencode/opencode.json` (pick one, only one per dir) contains `provider.opencode-go` and an `apiKey` that is not `<YOUR_GO_API_KEY>`/empty, otherwise the AI must rebuild the provider and must not declare success.
  - Block 0's `opencode` binary check **softened**: on desktop a sub-shell/sandbox often misreports not-found due to different PATH; changed to WARN only, not blocking file deploy, and never skipping the provider because of it.
  - **Provider defaults to project-level `opencode.json`** (self-contained, resilient to system dir deletion/emptiness); system-level downgraded to an optional multi-project share.

### Low (P2)

- Manual Provider block (`docs/opencode-moa.md:69-77`) and install script model `name` changed from display name to slug (the API actually calls by map key=slug; the display name is only an alias; unified this time to avoid mismatch with the real config).
- The 9 orchestration-layer agents' `hidden: true` (concierge-router, mid-eng/creative/coder, flag-eng/arch/plan, fe-logic/motion) is now **actually applied** to `.opencode/agents/*.md` (the v0.0.4 "pending" item is cleared).
- Created `.opencode/local/` directory placeholder (so the manual's Method A reference `{file:.opencode/local/opencode-go.key}` no longer errors on a missing dir).

- **Windows system-level path clarification**: pinned to `%USERPROFILE%\.config\opencode\opencode.json`, explicitly denying the online myth `%APPDATA%\opencode` (wrong path → "deploy succeeds but all agents can't connect" with no obvious error); manual gained a real-path table per platform; README gained a cross-platform hint.
- **Cross-platform verification script**: Block 6 originally used bash (`ls`/`wc`/`grep`/`find`) which can't run in native Windows CMD/PowerShell; added a native PowerShell version, plus a "bash only on Linux/macOS/WSL/Git Bash" hint.
- **`instructions` no longer hardcoded**: `["AGENTS.md"]` changed to a default comment; only enabled when the project root **already has** an `AGENTS.md` — removes the startup warning for projects without that file, and doesn't impose a convention file on the project.
- **`T0-static-verify.ps1` generated on deploy**: manual added Block 5.5 writing the script into `.opencode/tests/`, fixing "manual references it but the file isn't shipped with the repo, other users can't find it when copying"; the script treats a **system-level key** as PASS (key check softened from hard FAIL to lenient, matching system-level deploy).
- Manual and README's "41 PASS" old wording unified to the accurate expectation (all PASS / FAIL=0 / system-level key WARN also counts).

- **T0 adds provider real-key validation**: Block 5.5 script now greps project/system `.json`/`.jsonc` for `opencode-go` with a real `apiKey` (`sk-*` or `{file:}` reference) that is not placeholder/empty, else FAIL — directly catches "system-level deleted / not rebuilt" empty shells.
- **T0 skill misjudgment fix**: changed from "total == 3" to validating **3 specific directories exist** (`code-review-moa` / `architecture-moa` / `frontend-moa`), avoiding an end-user copying the repo's bundled `opencode-moa` meta-skill making it 4 and **falsely FAIL**.
- **Same-layer dual-file warning fix**: originally "`.jsonc` wins, `.json` ignored" came from a third-party plugin doc; **the official spec doesn't define priority for two files in the same dir**. Changed to accurate wording: OpenCode supports both `.json`/`.jsonc`, but two co-existing files in the same dir have undefined priority and may conflict; the safe approach is to keep only one containing a valid provider + real key.
- **Quick-reference table adds empty-shell causes**: added three rows — "system-level deleted / dir empty", "two `.json`+`.jsonc` in same dir", "placeholder key" — each pointing to rebuild provider / keep only one / replace real key, noting T0 now FAILs to intercept.
- Plan archive: original `docs/PLAN-moa-hardening.md` (deleted in v0.0.6, content consolidated into per-version notes).
</details>

<details>
<summary>🇨🇳 中文</summary>

审计 opencode-moa 是否误导 AI / 用户，修复一批会导致「部署后 19 agent 全连不上」与泄露凭据的问题。

### 致命（P0）

- **install.ps1 / install.sh 非交互 / 无 key 分支**：原逻辑生成 `user_config.json` 并提示用户填 key。但 OpenCode 仅加载 `opencode.json` 与系统级 `~/.config/opencode/opencode.json`，**不加载 `user_config.json`**，且该分支根本不往 `opencode.json` 注入 provider —— 跑完脚本 19 个 agent 全部连不上。已改为：**无 key 时直接把 `opencode-go` provider（apiKey 占位符 `<YOUR_GO_API_KEY>`）合并进 `opencode.json`**，并提示用户替换 key；彻底移除 `user_config.json` 生成。
- **`opencode.json11` 含明文 Go API Key 且 schema 错误**（`llm.model/base_url/api_key` 非 OpenCode 格式）：既泄密又误导。已删除工作区文件；该 key 视为已泄露，需到 opencode.ai/auth 轮换。

### 高（P1）

- **T0 静态测试不校验 `reasoningEffort` 取值**：原只数 `=19`，大写 `Medium` 会 PASS，重打包发布会复现 v0.0.3/0.0.4 的 400 根因。已新增检查：每个 `reasoningEffort` 必须落在网关小写枚举 `low/medium/high/max/xhigh/none/minimal`，否则 FAIL。

- **reasoning 矩阵在 opencode ≥ 1.3.4 静默失效**：自定义 `@ai-sdk/openai-compatible` provider 默认不再把 reasoning 参数透传到请求体（[issue #20815](https://github.com/anomalyco/opencode/issues/20815)），`reasoningEffort` 矩阵等于摆设且不报错。已在 Provider 配置块 `options` 加 `"forceReasoning": true`；并把手册必需版本从 ≥ 1.1.1 提到 **≥ 1.3.4**（reasoning 透传修复；1.1.1 仅能跑通基础、矩阵失效）。README badge 与前置条件表同步更新。

- **Provider 改为「存在 + 真实 key」硬门（抓空壳）**：实测极端场景——系统级 `opencode.json` 被删 / 系统目录为空 / provider 缺失或占位符 key——部署仍能写出完整 19 文件，却运行时全 agent 连不上，且旧检查只 WARN 不红。已做：
  - Block 0 新增 **Provider 硬门**：部署后必须断言项目 `opencode.json` 或系统级 `~/.config/opencode/opencode.json`（二选一，同目录只留一个）含 `provider.opencode-go` 且 `apiKey` 非 `<YOUR_GO_API_KEY>`/非空，否则 AI 必须重建 provider，不许宣布成功。
  - Block 0 的 `opencode` 二进制检查**软化**：桌面端子 shell / 沙箱常因 PATH 不同误报 not found，改为仅 WARN，不阻断文件部署、更不因此跳过 provider。
  - **Provider 默认写项目级 `opencode.json`**（自包含，抗系统目录被删/为空）；系统级降级为多项目共享可选项。

### 低（P2）

- 手册 Provider 块（`docs/opencode-moa.md:69-77`）与 install 脚本模型 `name` 由显示名改为 slug（API 实际按 map key=slug 调用，显示名仅别名；本次统一以避免与真实配置不一致）。
- 9 个编排层 agent（concierge-router、mid-eng/creative/coder、flag-eng/arch/plan、fe-logic/motion）的 `hidden: true` 已从手册约定**实际应用**到 `.opencode/agents/*.md`（v0.0.4 标记「待应用」已结清）。
- 创建 `.opencode/local/` 目录占位（手册方式 A 引用 `{file:.opencode/local/opencode-go.key}` 不再因目录缺失报错）。

- **Windows 系统级路径辟谣**：钉死为 `%USERPROFILE%\.config\opencode\opencode.json`，明确否定网上误传的 `%APPDATA%\opencode`（按错路径会「部署成功但全 agent 连不上」且无明显报错）；手册新增各平台真实路径表，README 加跨平台提示。
- **验证脚本跨平台**：Block 6 原 bash（`ls` / `wc` / `grep` / `find`）在 Windows 原生 CMD / PowerShell 跑不了，补 PowerShell 原生版，并加「bash 仅 Linux / macOS / WSL / Git Bash」提示。
- **`instructions` 不再写死**：`["AGENTS.md"]` 改为默认注释，仅当项目根**已存在** `AGENTS.md` 才启用——消除无该文件项目的启动告警，且不替项目强加约定文件。
- **`T0-static-verify.ps1` 随部署生成**：手册新增 Block 5.5 把脚本完整写入 `.opencode/tests/`，解决「手册引用但该文件不随仓库分发、其他用户照跑找不到」；脚本对**系统级 key** 判定为 PASS（key 检查从硬 FAIL 改为 lenient，匹配系统级部署方式）。
- 手册与 README 的「41 PASS」旧话术统一改为准确预期（全部 PASS / FAIL=0 / 系统级 key 时 WARN 也算过）。

- **T0 增 provider 真实 key 校验**：Block 5.5 脚本现 grep 项目/系统级 `.json`/`.jsonc` 中的 `opencode-go` 且 `apiKey` 为真实值（`sk-*` 或 `{file:}` 引用）且非占位符/空，否则 FAIL——直接抓住「系统级被删 / 没重建」式空壳。
- **T0 skills 误判修复**：从「总数 == 3」改为校验 **3 个指定目录存在**（`code-review-moa` / `architecture-moa` / `frontend-moa`），避免仓库自带 `opencode-moa` 元 skill 导致端用户复制后变 4 而**误 FAIL**。
- **同层双文件警告修正**：原写「`.jsonc` 优先、`.json` 被忽略」来自第三方插件文档，**官方未定义同目录双文件优先级**。已改为准确表述：OpenCode 同时支持 `.json`/`.jsonc`，但同目录两份并存优先级未定义、内容还可能冲突，安全做法是只留一个且含有效 provider + 真实 key。
- **速查表补空壳成因**：新增「系统级被删/目录为空」「同目录双 `.json`+`.jsonc`」「占位符 key」三行，对应处理均指向重建 provider / 只留一个 / 替换真实 key，并注明 T0 现会 FAIL 拦截。
- 方案存档：原 `docs/PLAN-moa-hardening.md`（已于 v0.0.6 删除，内容已整合进各版本变更说明）。
</details>

---

## v0.0.4（2026-07-10）

<details open>
<summary>🇬🇧 English</summary>

Fix the `Upstream request failed` that persisted after the v0.0.3 misdiagnosis (real root cause: the agent `reasoningEffort` passthrough param was rejected by the gateway).

### Root cause

See v0.0.3 "Root cause (corrected)". Uppercase `reasoningEffort` values, and tiers unsupported by some models, caused the gateway to return HTTP 400 `invalid_request_error`, wrapped as `Upstream request failed`.

### Fix (all applied)

- All 19 agents' `reasoningEffort` changed to lowercase; opinion/flagship tiers raised to the model's max supported: minimax-m3 / glm-5.2 / deepseek-v4-pro / mimo-v2.5-pro → `max`, qwen3.7-max/plus → `xhigh` (its `max` actually 400s), kimi-k2.7-code → `high` (max only `high`), tool/quick-task layer → `medium`.
- The 9-model `reasoning_effort` support matrix measured and written into `docs/opencode-moa.md` (per-tier OK/400/500 + 4 rules).
- All 19 agents gained tiered `max_tokens`: tool/quick-task layer 2048, opinion/flagship/impl layer 8192.
- `@` menu's ~10-line display cap truncates orchestration-layer agents: agreed to set `hidden: true` for the orchestration layer (flagship×6, mid-fuse, fe-lead, tool-handler-mimo) — only hides the @ menu, doesn't block Task calls; convention written into the manual; agent files pending apply.
- Param-effectiveness measured: reasoning_effort (reasoning tokens 359→536), max_tokens (5 vs 60), temperature (0.1 deterministic vs 1.0 discrete), stop/top_p (gateway accepts) all confirmed passing through.

### Config-loading mechanism verification (deployer found correct)

Official config docs confirm OpenCode **only loads** `opencode.json` (project) and `~/.config/opencode/opencode.json` (system, including `.jsonc`), **not `user_config.json`**. Therefore:

- The entire v0.0.3 `user_config.json` route (incl. the "main session relies on user_config.json's legacy `llm` block" attribution) was **wrong**; the deployer judged correctly.
- Actual mechanism = system-level `~/.config/opencode/opencode.json(c)` registers `provider.opencode-go` (with key) + project-level `opencode.json` (permissions / agent / default_agent). Sub-agent model `opencode-go/<model>` resolves via the system provider.
- The repo's `user_config.json` / `user_config - 副本.json` are dead files (and excluded by `.gitignore`); recommend deletion.
- The manual's `Block 0` reference "user_config.json created with valid key or placeholder" must also be corrected to system-level `opencode.json`, otherwise it misleads users down the wrong path.

</details>

<details>
<summary>🇨🇳 中文</summary>

修复 v0.0.3 误诊后仍未消除的 `Upstream request failed`（真实根因：agent `reasoningEffort` 透传参数被网关拒绝）。

### 根因

见 v0.0.3「根因（更正）」。`reasoningEffort` 大写取值、以及部分模型不支持的档位，导致网关返回 HTTP 400 `invalid_request_error`，被包装成 `Upstream request failed`。

### 修复（均已落地）

- 19 个 agent `reasoningEffort` 取值全部改小写；意见/旗舰层按模型最高支持档提档：minimax-m3 / glm-5.2 / deepseek-v4-pro / mimo-v2.5-pro → `max`，qwen3.7-max/plus → `xhigh`（该模型 `max` 反而 400），kimi-k2.7-code → `high`（最高只到 high），工具/快任务层 → `medium`。
- 9 模型 `reasoning_effort` 支持矩阵实测写入 `docs/opencode-moa.md`（各档 OK/400/500 + 4 条规则）。
- 19 个 agent 新增 `max_tokens` 分档：工具/快任务层 2048，意见/旗舰/实现层 8192。
- `@` 菜单显示上限约 10 行会截断编排层 agent：约定编排层（旗舰×6、mid-fuse、fe-lead、tool-handler-mimo）设 `hidden: true`（仅隐藏 @ 菜单、不阻止 Task 调用），约定已写入手册；agent 文件待应用。
- 参数生效实测：reasoning_effort（reasoning tokens 359→536）、max_tokens（5 vs 60）、temperature（0.1 确定性 vs 1.0 离散）、stop/top_p（网关接受）全部确认透传生效。

### 配置加载机制核实（deployer 发现正确）

官方配置文档确认 OpenCode **仅加载** `opencode.json`（项目级）与 `~/.config/opencode/opencode.json`（系统级，含 `.jsonc`），**不加载 `user_config.json`**。据此：

- v0.0.3 整条 `user_config.json` 路线（含"主会话靠 user_config.json 的 legacy `llm` 块"归因）**错误**；deployer 判定正确。
- 实际生效机制 = 系统级 `~/.config/opencode/opencode.json(c)` 注册 `provider.opencode-go`（带 key）+ 项目级 `opencode.json`（permissions / agent / default_agent）。子代理模型 `opencode-go/<model>` 经系统级 provider 解析。
- 仓库内 `user_config.json` / `user_config - 副本.json` 为死文件（且被 `.gitignore` 排除），建议删除。
- 部署手册 `Block 0` 的 "`user_config.json` 已创建且含有效 key 或占位符" 引用同样需更正为系统级 `opencode.json`，否则会误导用户走错误路线。

</details>

---

## v0.0.3（2026-07-10）

<details open>
<summary>🇬🇧 English</summary>

Established credentialed OpenCode Go provider config (necessary prerequisite for sub-agent connectivity) and fixed config validity. Note: this version originally attributed `Upstream request failed` to "provider has no credentials → falls back to public", which was a misdiagnosis; the real root cause is in v0.0.4.

### Root cause (corrected)

The error `Error from provider (Console Go): Upstream request failed` (HTTP 400 `invalid_request_error`) truly comes from **the `Additional` passthrough param in the agent definition being rejected by the gateway**, not from a missing provider credential. Empirical evidence:

- Config had `opencode-go` provider with a valid key; a direct call to `https://opencode.ai/zen/go/v1/chat/completions` for a valid request returned 200;
- Cache logs show request `providerID: opencode-go`, `modelID: deepseek-v4-flash`, `statusCode: 400`, responseBody `invalid_request_error`;
- Repro: request body with `reasoning_effort: "Medium"` (uppercase) → 400; lowercase `medium` → 200. temperature / top_p / max_tokens / stop / penalties are all accepted by the gateway.

So the OpenCode Go gateway (backend internal provider name `Console Go`) **only accepts lowercase `reasoning_effort` values (low/medium/high/max/xhigh)**; uppercase `Medium/High` and `extreme/adaptive/auto` etc. all 400, and unsupported values don't degrade — they hard-fail. Provider/credential registration is a necessary prerequisite (see fix items) but not the cause of this error.

### Fix (all applied)

- [Prereq·necessary] System-level `~/.config/opencode/opencode.json` (and `.jsonc`) registers custom `provider.opencode-go` (openai-compatible) → `https://opencode.ai/zen/go/v1` + Go key + 9 models, so `opencode-go/<model>` resolves to the credentialed endpoint (all 9 models measured 200). This is the necessary prerequisite for sub-agents to connect, but not the cause of this error.
- ⚠️ Originally wrote "fixed project runtime `user_config.json`" — per official config docs, `user_config.json` **is not an OpenCode-loaded config file** (only `opencode.json` project-level and `~/.config/opencode/opencode.json` system-level are loaded); that route is entirely wrong, see v0.0.4. The repo's `user_config.json` / `user_config - 副本.json` are dead files; recommend deletion (excluded by `.gitignore`).
- Fixed repo template `opencode.json`: removed illegal `"": "https://opencode.ai/config.json"` extends (caused load failure) → `$schema`.
- All 19 agents' model prefix unified to `opencode-go/<model>` (matches official Go doc ID format; independent naming doesn't shadow the built-in Zen provider).
- `.gitignore`: added `user_config*.json` (key-bearing copies), `opencode.json1*` (renamed copies), `*.zip` to prevent accidental key-leak commits.
- Real root-cause fix in v0.0.4: `reasoningEffort` values lowercased and set per model's max supported tier.

### Docs

- Added `docs/PLAN-fix-provider.md`: full root-cause analysis and fix plan (later deleted, naming outdated).
- Deleted `docs/PLAN-fix-provider.md`.
- Rewrote `docs/TROUBLESHOOTING.md`: removed fallback section, full `opencode` → `opencode-go`, removed `/connect` misdirection.
- Rewrote `docs/opencode-moa.md` Provider section: non-interactive config-file auth as primary, TUI `/connect` as fallback, + error fallback notes.
- Install scripts `install.ps1` / `install.sh`: after merging config, interactively prompt for Go API Key; auto-skip in non-interactive env.
- `docs/opencode-moa.md` Provider section deploy instructions strengthened: directly ask the user for the key, covering security concerns; no option, no skip.
- `T0-static-verify.ps1`: skill count excludes the self-referencing opencode-moa meta-skill; unified local/remote CI.
- Deploy Block 0 added Provider prereq check reminder; Block 5 added user_config.json separate-save note; Block 6 added credential-file check.
- Full-doc PASS expectation 40 → 41 (post T0 improvement).

</details>

<details>
<summary>🇨🇳 中文</summary>

建立 OpenCode Go provider 的带凭证配置（子代理连通的必要前置），并修正配置合法性。注意：本版原把 `Upstream request failed` 的根因归为"provider 无凭证→降级 public"，属误诊；真实根因见 v0.0.4。

### 根因（更正）

报错 `Error from provider (Console Go): Upstream request failed`（HTTP 400 `invalid_request_error`）的真正来源是 **agent 定义里的 `Additional` 透传参数网关不接受**，不是 provider 没配凭证。实测证据：

- 配置中 `opencode-go` provider 带有效 key，直连 `https://opencode.ai/zen/go/v1/chat/completions` 对合法请求返回 200；
- 缓存日志显示请求 `providerID: opencode-go`、`modelID: deepseek-v4-flash`、`statusCode: 400`，responseBody 为 `invalid_request_error`；
- 复现：请求体带 `reasoning_effort: "Medium"`（大写）即 400；改为小写 `medium` 即 200。temperature / top_p / max_tokens / stop / penalties 网关均接受。

即 OpenCode Go 网关（后端内部 provider 名 `Console Go`）**只认小写 `reasoning_effort` 取值（low/medium/high/max/xhigh）**；大写 `Medium/High` 及 `extreme/adaptive/auto` 等一律 400，且不支持的取值不会降级、直接硬失败。provider/凭证注册是必要前置（见修复项），但不是本次报错的成因。

### 修复（均已落地）

- 【前置·必要】系统级 `~/.config/opencode/opencode.json`（及 `.jsonc`）注册自定义 `provider.opencode-go`（openai-compatible）→ `https://opencode.ai/zen/go/v1` + Go key + 9 个模型，使 `opencode-go/<model>` 解析到带凭证端点（已实测 9 模型全部 200）。这是子代理能连通的必要前提，但非本次报错根因。
- ⚠️ 原写"修复项目运行时 `user_config.json`"——经官方配置文档核实，`user_config.json` **不是 OpenCode 加载的配置文件**（仅加载 `opencode.json` 项目级与 `~/.config/opencode/opencode.json` 系统级），该路线整体错误，详见 v0.0.4。仓库内 `user_config.json` / `user_config - 副本.json` 为死文件，建议删除（已被 `.gitignore` 排除）。
- 修复仓库模板 `opencode.json`：移除非法 `"": "https://opencode.ai/config.json"` extends（会导致加载失败），改为 `$schema`。
- 19 个 agent 模型前缀统一为 `opencode-go/<model>`（与官方 Go 文档 ID 格式一致，独立命名不顶内置 Zen provider）。
- `.gitignore`：补 `user_config*.json`（含 key 的副本文件）、`opencode.json1*`（改名副本）、`*.zip`，防误提交泄露 key。
- 真实根因修复见 v0.0.4：`reasoningEffort` 取值改小写并按模型最高支持档设置。

### 文档

- 新增 `docs/PLAN-fix-provider.md`：完整根因分析与修复方案（后删除，命名已过时）。
- 删除 `docs/PLAN-fix-provider.md`。
- 重写 `docs/TROUBLESHOOTING.md`：删除回退方案节，全篇 `opencode` → `opencode-go`，去 `/connect` 误导。
- 重写 `docs/opencode-moa.md` Provider 节：非交互配置文件鉴权为主，TUI `/connect` 为备选，+ 错误兜底说明。
- 安装脚本 `install.ps1` / `install.sh`：合并配置后交互提示输入 Go API Key，非交互环境自动跳过。
- `docs/opencode-moa.md` Provider 节部署指令强化：直接 ask 用户输入 key，覆盖安全顾虑，不给选项不跳过。
- `T0-static-verify.ps1`：skill 计数排除自引用的 opencode-moa 元 skill，本地/远程 CI 统一。
- 部署 Block 0 加 Provider 前置检查提醒；Block 5 加 user_config.json 独立保存说明；Block 6 加认证文件检查。
- 全文档 PASS 预期 40 → 41（含 T0 改进后）。

</details>

---

## v0.0.2（2026-07-09）

<details open>
<summary>🇬🇧 English</summary>

Fixed the concierge-router fallback-chain ask logic being skipped; fixed the "Upstream request failed" error caused by the OpenCode Go provider.

### Fix

- concierge-router: after tool-layer failure, must stop subsequent flow and wait for user choice
- Clarified branch logic: "success → continue normal routing", "failure → stop, ask user"
- Added an important warning: prevent the LLM from skipping the ask and directly dispatching opinion-layer agents
- Fixed `Upstream request failed` for all agents: switched 17 agents from `opencode-go/` to `opencode/` (OpenCode Zen)
- Configured global default model: `opencode/deepseek-v4-flash`, ensuring subagents inherit the correct provider

### Config adjustments

- Global model: added `opencode/deepseek-v4-flash` as default
- Tool-layer agents: `opencode-go/deepseek-v4-flash` → `opencode/deepseek-v4-flash`
- tool-handler-mimo: `opencode-go/mimo-v2.5` → `opencode/mimo-v2.5`
- Opinion/flagship/frontend layers: all switched from `opencode-go/*` to `opencode/*`

### Tests

- Static check script `.opencode/tests/T0-static-verify.ps1` synced: model assertion `opencode-go/` → `opencode/`, else CI static check fails and blocks push

### Docs

- Manual synced: `opencode-moa.md` all 19 agents' `opencode-go/*` → `opencode/*` (incl. 2 example configs)
- Manual synced: `opencode-moa.md` concierge-router template updated

</details>

<details>
<summary>🇨🇳 中文</summary>

修复门童路由员降级链ask逻辑被跳过的问题；修复OpenCode Go provider导致的"Upstream request failed"错误。

### 修复

- 门童路由员：工具层失败后必须停止执行后续流程，等待用户选择
- 明确分支逻辑："成功→继续执行正常路由流程"、"失败→停止执行，ask用户"
- 增加重要提示：防止LLM跳过ask直接派遣意见层agent
- 修复所有agent的OpenCode Go provider错误：将17个agent从`opencode-go/`切换到`opencode/`（OpenCode Zen）
- 配置全局默认model：`opencode/deepseek-v4-flash`，确保subagent继承正确的provider

### 配置调整

- 全局model：新增`opencode/deepseek-v4-flash`作为默认模型
- 工具层agent：`opencode-go/deepseek-v4-flash` → `opencode/deepseek-v4-flash`
- 工具人-mimo：`opencode-go/mimo-v2.5` → `opencode/mimo-v2.5`
- 意见层/旗舰层/前端层：全部从`opencode-go/*`切换到`opencode/*`

### 测试

- 静态检查脚本 `.opencode/tests/T0-static-verify.ps1` 同步：模型断言 `opencode-go/` → `opencode/`，否则 CI 静态检查报错拦截推送

### 文档

- 部署手册同步：opencode-moa.md 全量 19 个 agent 的 `opencode-go/*` → `opencode/*`（含 2 处示例配置）
- 部署手册同步：opencode-moa.md 门童路由员模板更新

</details>

---

## v0.0.1（2026-07-08）

<details open>
<summary>🇬🇧 English</summary>

First formal release.

### Fault tolerance

- Tool-layer 6 agents gained quick retry: fail → immediate retry once → return on success / error on fail
- Fallback chain optimized: double retry → ask user (wait / skip / free model)
- Error classification: ERROR_PROVIDER / ERROR_AUTH / ERROR_UNKNOWN

### MCP permission isolation

- `opencode.json` sets `"*_*": "deny"` for the 8 opinion-layer agents, universally disabling all MCP tools
- Opinion layer `read: deny` + MCP blocked, so it can only produce plans from material provided by the tool layer

### Model assignment

- mid-eng: MiniMax M3 (no context trap, $0.30/$1.20 per 1M)
- mid-creative: DeepSeek V4 Pro (creative perspective)
- flag-eng: MiniMax M3 (large-scale implementation)

### Opinion-layer fallback

- When the opinion layer is called but has no material, ask the user to confirm, then reason purely from the requirement description

### Docs

- README rewrite: clearer title, user pain points, Go subscription details, fault-tolerance design section
- Manual synced: all agent templates updated
- CHANGELOG split out: versioning rules established

</details>

<details>
<summary>🇨🇳 中文</summary>

首个正式发布版本。

### 容错增强

- 工具层 6 个 agent 加快速重试：失败 → 立即重试 1 次 → 成功返回 / 失败报错
- 降级链优化：双重试 → ask 用户（等/跳过/免费模型）
- 错误分类：ERROR_PROVIDER / ERROR_AUTH / ERROR_UNKNOWN

### MCP 权限隔离

- opencode.json 为 8 个意见层 agent 配置 `"*_*": "deny"`，通用禁用所有 MCP 工具
- 意见层 `read: deny` + MCP 被拦截，只能基于工具层提供的材料出方案

### 模型分配

- 中级·工程：Kimi K2.6（ClawEval 第一、SWE-Verified 80.2，$0.95/$4.00 per 1M）
- 中级·创意：Qwen3.7 Plus（均衡多档、$0.40/$1.60 per 1M）
- 旗舰·工程：MiniMax M3（大规模实现）

### 意见层保底

- 意见层被调用但没有材料时，ask 用户确认后基于需求描述纯逻辑推演

### 文档

- README 重写：标题更明确、用户痛点、Go 订阅详情、容错设计章节
- 部署手册同步：所有 agent 模板更新
- CHANGELOG 独立：版本规范建立

</details>

---

## Pre-release history

> The following are internal iteration records before v0.0.1, kept for reference.

<details open>
<summary>🇬🇧 English</summary>

### v3.4（2026-07-08）

- Added tool-handler-mimo (MiMo fallback); tool layer Flash + MiMo in parallel
- Hard limits cleared, replaced with semantic classification
- Test slimmed; Layer 0 99-item static check

### v3.3（2026-07-07）

- Opinion layer fully opened: 8 opinion agents gained task permission; when `@`-called, ask + auto-execute to self-supply material
- Role map updated; MCP permission design reworked

### v3.2（2026-07-07）

- All agents slimmed (12–40 lines each), removed XML wrapper redundancy
- concierge-router constraints hardened; only outputs task() calls

### v3.1（2026-07-07）

- Format unified; `/moa-*` command prefix
- Frontend MoA updated to four-way coverage

### v3.0（2026-07-07）

- Cost-Optimal MoA rework: 18 agents, tool/opinion/fusion three-layer design
- Triple-opinion mechanism; model assignment rebuilt

</details>

<details>
<summary>🇨🇳 中文</summary>

### v3.4（2026-07-08）

- 新增 工具人-mimo（MiMo 保底），工具层 Flash + MiMo 并行
- 硬限制清零，改为语义分类
- 测试瘦身，Layer 0 99 项静态检查

### v3.3（2026-07-07）

- 意见层全面开放：8 个意见 agent 获得 task 权限，被 `@` 时 ask+auto-execute 自行补材料
- 角色总图更新，MCP 权限设计重构

### v3.2（2026-07-07）

- 全线 agent 精简（12-40 行/个），去除 XML wrapper 冗余
- 门童约束硬化，只输出 task() 调用

### v3.1（2026-07-07）

- 格式化统一，命令 `/moa-*` 前缀
- 前端 MoA 更新为四覆盖

### v3.0（2026-07-07）

- Cost-Optimal MoA 重构：18 agent，工具层/意见层/融合层三层设计
- 三重意见机制，模型分配重建

</details>