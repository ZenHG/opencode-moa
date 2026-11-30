# T0-static-verify.ps1 — 99 项静态检查 (0 token)
# 验证: 模型分配、权限分组、基础设施

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$base = Join-Path (Split-Path (Split-Path $scriptDir)) ""
$agentDir = Join-Path $base ".opencode/agents"
$cmdDir  = Join-Path $base ".opencode/commands"
$skillDir = Join-Path $base ".opencode/skills"

$pass = 0; $fail = 0

function Check($name, $ok) {
    if ($ok) { $script:pass++; Write-Host "  [PASS] $name" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $name" -ForegroundColor Red }
}

Write-Host "`n=== 基础设施 ===" -ForegroundColor Yellow
Check "agents dir" (Test-Path "$agentDir")
Check "commands dir" (Test-Path "$cmdDir")
Check "skills dir" (Test-Path "$skillDir")
Check "opencode.json" (Test-Path (Join-Path $base "opencode.json"))

Write-Host "`n=== Agent count ===" -ForegroundColor Yellow
$agents = Get-ChildItem "$agentDir/*.md" -ErrorAction SilentlyContinue
Check "Agent files = 21" ($agents.Count -eq 21)

Write-Host "`n=== Command count ===" -ForegroundColor Yellow
$cmds = Get-ChildItem "$cmdDir/*.md" -ErrorAction SilentlyContinue
Check "Command files = 5" ($cmds.Count -eq 5)

Write-Host "`n=== Skill count ===" -ForegroundColor Yellow
$skills = Get-ChildItem "$skillDir/*/SKILL.md" -ErrorAction SilentlyContinue | Where-Object { $_.FullName -notmatch "[/\\]opencode-moa[/\\]SKILL\.md$" }
Check "Skill files = $($skills.Count) (excl. meta)" ($skills.Count -ge 1)

Write-Host "`n=== Command prefix ===" -ForegroundColor Yellow
$moaCmds = Get-ChildItem "$cmdDir/moa-*.md" -ErrorAction SilentlyContinue
Check "moa- commands = 5" ($moaCmds.Count -eq 5)

Write-Host "`n=== Model assignment ===" -ForegroundColor Yellow

$expectedModels = @{
    "门童" = "deepseek-v4.1-flash#t0.1-high"
    "工具人"     = "deepseek-v4.1-flash#t0.1-high"
    "工具人-mimo" = "mimo-v2.6-flash#t0.1"
    "闪电侠"     = "deepseek-v4.1-flash#t0.2-high"
    "视觉翻译"  = "qwen3.7-plus#t0.2"
    "中级·工程"  = "kimi-k3.1-pro#high"
    "中级·创意"  = "qwen3.7-plus#t0.5"
    "中级·码农"  = "deepseek-v4.1-flash#t0.3-high"
    "中级·融合"  = "deepseek-v4.1-flash#t0.3-high"
    "旗舰·架构"  = "qwen3.8-max#t0.4-xhigh"
    "旗舰·规划"  = "deepseek-v4.1-flash#t0.4-max"
    "旗舰·工程"  = "deepseek-v4.1-flash#t0.5-max"
    "旗舰·融合"  = "kimi-k3.1-pro#high"
    "旗舰·执行"  = "deepseek-v4.1-flash#t0.2-max"
    "旗舰·质检"  = "deepseek-v4-pro#t0.2-max"
    "前端·还原"  = "qwen3.7-plus#t0.3"
    "前端·逻辑"  = "qwen3.7-plus#t0.4"
    "前端·动效"  = "mimo-v2.6-pro#t0.5"
    "前端·总工"  = "deepseek-v4.1-flash#t0.5-max"
    "残差提取"  = "deepseek-v4.1-flash#t0.3-high"
    "融合·保底"  = "deepseek-v4-pro#t0.3-max"
}

foreach ($name in $expectedModels.Keys) {
    $file = Join-Path $agentDir "$name.md"
    if (Test-Path $file) {
        $content = Get-Content $file -Raw -Encoding utf8
        $hasModel = $content -match "(?m)^model:\s*opencode-go/$([regex]::Escape($expectedModels[$name]))\s*$"
        Check "$($name) model=$($expectedModels[$name])" $hasModel
    } else {
        Check "$($name) file exists" $false
    }
}

Write-Host "`n=== V1 frontmatter fields removed ===" -ForegroundColor Yellow
$v1Fields = @('temperature', 'reasoningEffort', 'lsp')
foreach ($fld in $v1Fields) {
    $hit = 0
    foreach ($f in (Get-ChildItem "$agentDir/*.md")) {
        $c = Get-Content $f.FullName -Raw -Encoding utf8
        $hit += ([regex]::Matches($c, "(?m)^${fld}:")).Count
    }
    Check "$fld = 0 (V2 已下沉/移除)" ($hit -eq 0)
}

Write-Host "`n=== permissions array (V2) ===" -ForegroundColor Yellow
$permMissing = 0
foreach ($f in (Get-ChildItem "$agentDir/*.md")) {
    $c = Get-Content $f.FullName -Raw -Encoding utf8
    $fm = [regex]::Match($c, '(?s)\A---\r?\n(.*?)\r?\n---').Groups[1].Value
    if ($fm -notmatch '(?m)^permissions:\s*$') { $permMissing++ }
}
Check "permissions array present in 21 agents" ($permMissing -eq 0)

Write-Host "`n=== Permission groups ===" -ForegroundColor Yellow
function Get-AgentPerm([string]$name) {
    $c = Get-Content (Join-Path $agentDir "$name.md") -Raw -Encoding utf8
    $fm = [regex]::Match($c, '(?s)\A---\r?\n(.*?)\r?\n---').Groups[1].Value
    $blk = [regex]::Match($fm, '(?ms)^permissions:\s*\r?\n(.*)\z').Groups[1].Value
    $rules = @()
    $cur = $null
    foreach ($line in ($blk -split "`r?`n")) {
        if ($line -match '^\s*-\s*action:\s*"?([^"\r\n]+?)"?\s*$') {
            if ($cur) { $rules += [pscustomobject]$cur }
            $cur = @{ action = $Matches[1].Trim(); resource = $null; effect = $null }
        }
        elseif ($cur -and $line -match '^\s*resource:\s*"?([^"\r\n]*?)"?\s*$') { $cur.resource = $Matches[1].Trim() }
        elseif ($cur -and $line -match '^\s*effect:\s*"?([A-Za-z_]+)"?\s*$') { $cur.effect = $Matches[1].Trim() }
    }
    if ($cur) { $rules += [pscustomobject]$cur }
    return @($rules)
}
$toolAgents = @("工具人", "工具人-mimo", "视觉翻译")
foreach ($a in $toolAgents) {
    $p = Get-AgentPerm $a
    Check "$($a) edit=deny" (@($p | Where-Object { $_.action -eq 'edit' -and $_.effect -eq 'deny' }).Count -eq 1)
    Check "$($a) shell base=deny" (@($p | Where-Object { $_.action -eq 'shell' -and $_.resource -eq '*' -and $_.effect -eq 'deny' }).Count -eq 1)
}
$forensicAgents = @("工具人", "工具人-mimo")
$forensicAllow = @('git status *','git diff *','git log *','grep *','rg *','Select-String *','ls *','Get-ChildItem *','Get-Content *','pwsh .opencode/tests/*')
foreach ($a in $forensicAgents) {
    $p = Get-AgentPerm $a
    $got = @($p | Where-Object { $_.action -eq 'shell' -and $_.effect -eq 'allow' } | ForEach-Object { $_.resource })
    $miss = @($forensicAllow | Where-Object { $got -notcontains $_ })
    Check "$a forensic shell allow covers 10 (missing: $($miss -join ','))" ($miss.Count -eq 0)
    $forbidden = @($got | Where-Object { $_ -match 'npm run|rm |del |Remove-Item|format|shutdown|git push' })
    Check "$a has no arbitrary-exec shell allow (bad: $($forbidden -join ','))" ($forbidden.Count -eq 0)
    Check "$a subagent(*)=deny" (@($p | Where-Object { $_.action -eq 'subagent' -and $_.resource -eq '*' -and $_.effect -eq 'deny' }).Count -eq 1)
}

$taskDenyAgents = @("工具人", "工具人-mimo")
foreach ($a in $taskDenyAgents) {
    $p = Get-AgentPerm $a
    Check "$($a) subagent(*)=deny" (@($p | Where-Object { $_.action -eq 'subagent' -and $_.resource -eq '*' -and $_.effect -eq 'deny' }).Count -eq 1)
}

$execAgents = @("闪电侠", "旗舰·执行", "前端·还原")
foreach ($a in $execAgents) {
    $p = Get-AgentPerm $a
    Check "$($a) edit=allow" (@($p | Where-Object { $_.action -eq 'edit' -and $_.effect -eq 'allow' }).Count -eq 1)
    Check "$($a) no shell block (global single-source)" (@($p | Where-Object { $_.action -eq 'shell' }).Count -eq 0)
    Check "$($a) subagent(*)=deny" (@($p | Where-Object { $_.action -eq 'subagent' -and $_.resource -eq '*' -and $_.effect -eq 'deny' }).Count -eq 1)
}

$routerPerm = Get-AgentPerm "门童"
Check "门童 no subagent deny (must reach 21 agents)" (@($routerPerm | Where-Object { $_.action -eq 'subagent' -and $_.effect -eq 'deny' }).Count -eq 0)
Check "门童 read=deny" (@($routerPerm | Where-Object { $_.action -eq 'read' -and $_.effect -eq 'deny' }).Count -eq 1)
Check "门童 可跑验证器（pwsh .opencode/tests/*）" (@($routerPerm | Where-Object { $_.action -eq 'shell' -and $_.resource -eq 'pwsh .opencode/tests/*' -and $_.effect -eq 'allow' }).Count -eq 1)
Check "门童 无宽泛 shell allow" (@($routerPerm | Where-Object { $_.action -eq 'shell' -and $_.resource -eq '*' -and $_.effect -eq 'allow' }).Count -eq 0)

Write-Host "`n=== verify-first 规则（声明项必须有断言）===" -ForegroundColor Yellow
$routerRaw2 = Get-Content (Join-Path $agentDir "门童.md") -Raw -Encoding utf8
Check "门童 含 verify-first 段" ($routerRaw2 -match '## 验证优先（verify-first）')
Check "门童 判据取 state.json 的 repro" ($routerRaw2 -match 'repro' -and $routerRaw2 -match 'state\.json')
Check "门童 通过判据 = exit=0 且 FAIL: 0" ($routerRaw2 -match 'exit=0' -and $routerRaw2 -match 'FAIL: 0')
Check "门童 无人值守失败不升级" ($routerRaw2 -match '无人值守（LongLoop）→ 不升级')
Check "门童 留痕 gate= 日志" ($routerRaw2 -match 'gate=<')
$toolRaw = Get-Content (Join-Path $agentDir "工具人.md") -Raw -Encoding utf8
Check "工具人 回传 exit= 与汇总行" ($toolRaw -match 'exit=<退出码>' -and $toolRaw -match '汇总行')
Check "工具人 禁止把没跑写成通过" ($toolRaw -match '禁止把「命令没跑」写成「通过」')
$loopRaw = Get-Content (Join-Path $base 'longloop/long-loop.ps1') -Raw -Encoding utf8
Check "long-loop 含 verify-first 与失败不升级" ($loopRaw -match '验证优先（verify-first）' -and $loopRaw -match '验证失败不升级')
$runAllRaw = Get-Content (Join-Path $base '.opencode/tests/run-all.ps1') -Raw -Encoding utf8
Check "run-all 退出码反映 Layer0" ($runAllRaw -match 'exit \$l0')

Write-Host "`n=== 证据根规则（残差提取）===" -ForegroundColor Yellow
$residRaw = Get-Content (Join-Path $agentDir "残差提取.md") -Raw -Encoding utf8
Check "残差提取 去重键 = kind+ref" ($residRaw -match 'kind\+ref')
Check "残差提取 按根计不按票" ($residRaw -match '按根去重，非按票')
Check "残差提取 引用不可解析 → unverifiable" ($residRaw -match 'parsed=false' -and $residRaw -match 'unverifiable')
Check "残差提取 冲突不消解 resolved:false" ($residRaw -match 'resolved: false')
Check "残差提取 输出节 = ---断言与证据根---" ($residRaw -match '---断言与证据根---')

Write-Host "`n=== 冲突集不消解（融合层）===" -ForegroundColor Yellow
foreach ($n in @('旗舰·融合','中级·融合','融合·保底')) {
    $r = Get-Content (Join-Path $agentDir "$n.md") -Raw -Encoding utf8
    Check "$n 含 ---冲突集--- 节" ($r -match '---冲突集---')
    Check "$n resolved: false" ($r -match 'resolved: false')
    Check "$n 不裁决/不择一" ($r -match '不裁决' -and $r -notmatch '矛盾型 → 择一')
}
$flagshipFuse = Get-Content (Join-Path $agentDir "旗舰·融合.md") -Raw -Encoding utf8
Check "旗舰·融合 读出须引用证据根、禁引票数" ($flagshipFuse -match '引用证据根 id' -and $flagshipFuse -match '禁止引用票数')

Write-Host "`n=== Install script consistency ===" -ForegroundColor Yellow
$installPs1 = Join-Path $base "install.ps1"
$installSh = Join-Path $base "install.sh"
$staleAgentCountPatterns = @(
    "19 agents",
    "19 个 agent",
    "期望 19",
    "Agents: 19",
    "agentCount -eq 19",
    "AGENT_COUNT -eq 19"
)
foreach ($scriptPath in @($installPs1, $installSh)) {
    if (Test-Path $scriptPath) {
        $scriptContent = Get-Content $scriptPath -Raw -Encoding utf8
        $hasStalePattern = $false
        foreach ($pattern in $staleAgentCountPatterns) {
            if ($scriptContent -like "*$pattern*") { $hasStalePattern = $true }
        }
        Check "$(Split-Path $scriptPath -Leaf) has no stale 19-agent wording" (-not $hasStalePattern)
    } else {
        Check "$(Split-Path $scriptPath -Leaf) exists" $false
    }
}

Write-Host "`n=== opencode.json permission security (V2 ordered ruleset) ===" -ForegroundColor Yellow
$ocJsonRaw = Get-Content (Join-Path $base "opencode.json") -Raw -Encoding utf8
$oc = $ocJsonRaw | ConvertFrom-Json
Check "no instructions AGENTS.md reference" ($ocJsonRaw -notmatch '"instructions"')
$leftovers = @($oc.PSObject.Properties.Name | Where-Object { $_ -in @('permission','agent','provider','snapshot','subagent_depth') })
Check "no V1 leftovers (permission/agent/provider/snapshot/subagent_depth)" ($leftovers.Count -eq 0)
Check "global * ask" (@($oc.permissions | Where-Object { $_.action -eq '*' -and $_.resource -eq '*' -and $_.effect -eq 'ask' }).Count -eq 1)
Check "shell * ask" (@($oc.permissions | Where-Object { $_.action -eq 'shell' -and $_.resource -eq '*' -and $_.effect -eq 'ask' }).Count -eq 1)
$permRules = @($oc.permissions)
$shellAllow = @($permRules | Where-Object { $_.action -eq 'shell' -and $_.effect -eq 'allow' } | ForEach-Object { $_.resource })
foreach ($k in @('git status *','git diff *','git log *','grep *','rg *','ls *','Get-ChildItem *','Get-Content *','Select-String *','cd *','npm run test *','npm run build *','pwsh .opencode/tests/*')) {
    Check "shell allow: $k" ($shellAllow -contains $k)
}
foreach ($k in @('rm *','del *','Remove-Item *','rd *','rmdir *')) {
    Check "shell ask: $k" (@($permRules | Where-Object { $_.action -eq 'shell' -and $_.resource -eq $k -and $_.effect -eq 'ask' }).Count -eq 1)
}
Check "read *.env deny" (@($permRules | Where-Object { $_.action -eq 'read' -and $_.resource -eq '*.env' -and $_.effect -eq 'deny' }).Count -eq 1)
Check "read *.env.example allow" (@($permRules | Where-Object { $_.action -eq 'read' -and $_.resource -eq '*.env.example' -and $_.effect -eq 'allow' }).Count -eq 1)
Check "external_directory ask (V1 parity)" (@($permRules | Where-Object { $_.action -eq 'external_directory' -and $_.effect -eq 'ask' }).Count -eq 1)
Check "npm run downgraded to test/build" ((@($permRules | Where-Object { $_.action -eq 'shell' -and $_.resource -eq 'npm run *' }).Count -eq 0) -and (@($permRules | Where-Object { $_.action -eq 'shell' -and $_.resource -like 'npm run *' -and $_.effect -eq 'allow' }).Count -eq 2))
$denyBackstop = @('git push *','git reset --hard *','git clean -*','rm -rf *','rm -fr *','format *','shutdown *')
$denyMiss = @()
foreach ($pat in $denyBackstop) {
    $hit = @($permRules | Where-Object { $_.action -eq 'shell' -and $_.resource -eq $pat -and $_.effect -eq 'deny' }).Count
    if ($hit -ne 1) { $denyMiss += $pat }
}
Check "destructive deny backstop present (missing: $($denyMiss -join ','))" ($denyMiss.Count -eq 0)
Check "shell 无 TEMP/TMP 子串 allow（防任意执行）" ((@($permRules | Where-Object { $_.action -eq 'shell' -and $_.resource -like '*TEMP*' }).Count -eq 0) -and (@($permRules | Where-Object { $_.action -eq 'shell' -and $_.resource -like '*/tmp/*' }).Count -eq 0))
Check "shell env 读取 deny + 路径穿越/--pre deny" ((@($permRules | Where-Object { $_.action -eq 'shell' -and $_.resource -like '*env*' -and $_.effect -eq 'deny' }).Count -ge 2) -and (@($permRules | Where-Object { $_.resource -eq 'pwsh *..*' -and $_.effect -eq 'deny' }).Count -eq 1) -and (@($permRules | Where-Object { $_.resource -eq 'rg *--pre*' -and $_.effect -eq 'deny' }).Count -eq 1))
Check "experimental.subagent_depth = 2" ($oc.experimental.subagent_depth -eq 2)
Check "experimental.todo = true" ($oc.experimental.todo -eq $true)
Check "compaction.buffer = 15000" ($oc.compaction.buffer -eq 15000)
Check "snapshots = true" ($oc.snapshots -eq $true)
Check "mcp.servers.moa-loop disabled=false" ($oc.mcp.servers.'moa-loop'.disabled -eq $false)
$agentBlockCount = @($oc.agents.PSObject.Properties.Name).Count
Check "agent override blocks = 15" ($agentBlockCount -eq 15)
$mcpDenyCount = @($permRules | Where-Object { $_.action -eq '*_*' -and $_.effect -eq 'deny' }).Count + @($oc.agents.PSObject.Properties.Value.permissions | Where-Object { $_.action -eq '*_*' -and $_.effect -eq 'deny' }).Count
Check "MCP deny (*_*) in 15 agent blocks only" ($mcpDenyCount -eq 15)
$isolatedAgents = @("中级·工程","中级·创意","中级·码农","中级·融合","旗舰·架构","旗舰·规划","旗舰·工程","旗舰·融合","前端·逻辑","前端·动效","前端·总工","融合·保底","残差提取")
foreach ($a in $isolatedAgents) {
    $p = @($oc.agents.$a.permissions)
    $eff = { param($act) @($p | Where-Object { $_.action -eq $act -and $_.effect -eq 'deny' }).Count -gt 0 }
    Check "$a read=deny" (& $eff 'read')
    Check "$a shell=deny" (& $eff 'shell')
    Check "$a no self-fetch (grep/glob/list/webfetch)" ((& $eff 'grep') -and (& $eff 'glob') -and (& $eff 'list') -and (& $eff 'webfetch'))
}

Write-Host "`n=== Agent permissions contract (material source, V2) ===" -ForegroundColor Yellow
$opinionTaskAgents = @("中级·工程","中级·创意","中级·码农","旗舰·架构","旗舰·规划","旗舰·工程","前端·逻辑","前端·动效")
foreach ($a in $opinionTaskAgents) {
    $p = Get-AgentPerm $a
    Check "$a subagent(工具人)=allow (取证)" (@($p | Where-Object { $_.action -eq 'subagent' -and $_.resource -eq '工具人' -and $_.effect -eq 'allow' }).Count -eq 1)
}
$fusionInnerAgents = @("中级·融合","旗舰·融合","前端·总工","融合·保底","残差提取")
foreach ($a in $fusionInnerAgents) {
    $p = Get-AgentPerm $a
    Check "$a subagent(*)=deny (纯内联)" (@($p | Where-Object { $_.action -eq 'subagent' -and $_.resource -eq '*' -and $_.effect -eq 'deny' }).Count -eq 1)
    Check "$a read=deny (纯内联)" (@($p | Where-Object { $_.action -eq 'read' -and $_.effect -eq 'deny' }).Count -eq 1)
}
$qaPerm = Get-AgentPerm "旗舰·质检"
Check "旗舰·质检 subagent(工具人)=allow (独立取证)" (@($qaPerm | Where-Object { $_.action -eq 'subagent' -and $_.resource -eq '工具人' -and $_.effect -eq 'allow' }).Count -eq 1)
Check "旗舰·质检 read=allow (能读不能写)" ((@($qaPerm | Where-Object { $_.action -eq 'read' -and $_.effect -eq 'deny' }).Count -eq 0))
Check "旗舰·质检 edit=deny" (@($qaPerm | Where-Object { $_.action -eq 'edit' -and $_.effect -eq 'deny' }).Count -eq 1)
Check "旗舰·质检 shell base=deny + 取证 allow" ((@($qaPerm | Where-Object { $_.action -eq 'shell' -and $_.resource -eq '*' -and $_.effect -eq 'deny' }).Count -eq 1) -and (@($qaPerm | Where-Object { $_.action -eq 'shell' -and $_.effect -eq 'allow' }).Count -ge 10))
$qaRaw = Get-Content (Join-Path $agentDir "旗舰·质检.md") -Raw -Encoding utf8
Check "旗舰·质检 证书四字段" ($qaRaw -match 'claim:' -and $qaRaw -match 'result:' -and $qaRaw -match 'rerun:' -and $qaRaw -match 'judge:')
Check "旗舰·质检 P0/P1 双源复现" ($qaRaw -match '双源复现')
Check "旗舰·质检 禁止自评" ($qaRaw -match '禁止自评')
$execPerm = @($oc.agents.'旗舰·执行'.permissions)
$execDeny = @($execPerm | Where-Object { $_.action -in @('read','shell') -and $_.effect -eq 'deny' })
Check "旗舰·执行 keeps read/shell (executor)" ($execDeny.Count -eq 0)
Check "旗舰·执行 moa-loop_* allow (LongLoop state writes)" (@($execPerm | Where-Object { $_.action -eq 'moa-loop_*' -and $_.effect -eq 'allow' }).Count -eq 1)
$askStarCount = @($permRules | Where-Object { $_.resource -eq '*' -and $_.effect -eq 'ask' }).Count
Check 'ask rules on resource * = 3 (any/shell/external_directory)' ($askStarCount -eq 3)

Write-Host "`n=== task whitelist consistency (opencode.json / router / installers) ===" -ForegroundColor Yellow
$taskWhitelist = @($permRules | Where-Object { $_.action -eq 'subagent' -and $_.effect -eq 'allow' } | ForEach-Object { $_.resource })
Check "task whitelist = 20" ($taskWhitelist.Count -eq 20)
$routerRaw = Get-Content (Join-Path $agentDir "门童.md") -Raw -Encoding utf8
$routerMissing = @($taskWhitelist | Where-Object { $routerRaw -notmatch [regex]::Escape($_) })
Check "router body covers all 21 downstream agents (missing: $($routerMissing -join ','))" ($routerMissing.Count -eq 0)
$router = Get-Content (Join-Path $agentDir "门童.md") -Raw -Encoding utf8
Check "门童 唯一合法格式 + invalid 映射" ($router -match '唯一合法格式' -and $router -match "unavailable tool 'invalid'")
foreach ($inst in @((Join-Path $base "install.ps1"), (Join-Path $base "install.sh"))) {
    if (Test-Path $inst) {
        $ic = Get-Content $inst -Raw -Encoding utf8
        $names = @([regex]::Matches($ic, '"action":\s*"subagent",\s*"resource":\s*"([^"]+)",\s*"effect":\s*"allow"') | ForEach-Object { $_.Groups[1].Value })
        $missing = @($taskWhitelist | Where-Object { $names -notcontains $_ })
        Check "$(Split-Path $inst -Leaf) whitelist covers all 21 (missing: $($missing -join ','))" ($missing.Count -eq 0)
    }
}

Write-Host "`n=== Platform-specific deny branches in installers (V2) ===" -ForegroundColor Yellow
if (Test-Path $installPs1) {
    $ic = Get-Content $installPs1 -Raw -Encoding utf8
    Check "install.ps1 has platform branch" ($ic -match '\$IsWindows -or \$env:OS')
    Check "install.ps1 filters permissions by resource" ($ic -match '\$moaConfig\.permissions' -and $ic -match 'Where-Object \{ \$_\.resource -notin \$denyRes')
    Check "install.ps1 embeds V2 config (no V1 keys)" ($ic -match '"permissions": \[' -and $ic -notmatch '"permission": \{')
}
if (Test-Path $installSh) {
    $ic = Get-Content $installSh -Raw -Encoding utf8
    Check "install.sh has mingw/msys/cygwin detect" ($ic -match 'mingw\|msys\|cygwin')
    Check "install.sh filters permissions by resource" ($ic -match '\.permissions \|= map\(select\(\.resource as \$r' -and $ic -match 'index\(\$r\)\) == null')
    Check "install.sh embeds V2 config (no V1 keys)" ($ic -match '"permissions": \[' -and $ic -notmatch '"permission": \{')
}

Write-Host "`n=== Go catalog snapshot & model/variant consistency ===" -ForegroundColor Yellow
$catalogPath = Join-Path $base ".opencode/tests/go-catalog.json"
if (Test-Path $catalogPath) {
    $cat = Get-Content $catalogPath -Raw -Encoding utf8 | ConvertFrom-Json
    $catModels = @($cat.models.PSObject.Properties)
    Check "catalog exists with models ($($catModels.Count))" ($catModels.Count -gt 0)
    Check "catalog fetched date present" ($null -ne $cat.fetched)
    $usedModels = @($expectedModels.Values | ForEach-Object { ($_ -split '#')[0] -replace '^opencode-go/', '' } | Sort-Object -Unique)
    $declared = @($oc.providers.'opencode-go'.models.PSObject.Properties.Name)
    $onlyDecl = @($declared | Where-Object { $usedModels -notcontains $_ })
    $onlyUsed = @($usedModels | Where-Object { $declared -notcontains $_ })
    Check "declared models == in-use models (extra: $($onlyDecl -join ',') / missing: $($onlyUsed -join ','))" ($onlyDecl.Count -eq 0 -and $onlyUsed.Count -eq 0)
    $limitBad = @()
    foreach ($m in $declared) {
        $cm = $cat.models.$m
        $dm = $oc.providers.'opencode-go'.models.$m
        if (-not $cm) { $limitBad += "$m(not-in-catalog)"; continue }
        if ($cm.limit.context -ne $dm.limit.context -or $cm.limit.output -ne $dm.limit.output) { $limitBad += "$m(limit)" }
        if ([bool]$cm.temperature -ne [bool]$dm.capabilities.temperature) { $limitBad += "$m(temperature)" }
    }
    Check "declared limit/capabilities match catalog (bad: $($limitBad -join ','))" ($limitBad.Count -eq 0)
    $missingInCat = @($usedModels | Where-Object { -not $cat.models.$_ })
    Check "all in-use models exist in catalog (missing: $($missingInCat -join ','))" ($missingInCat.Count -eq 0)
} else {
    Check "go-catalog.json exists" $false
}

Write-Host "`n=== dead model ids must not appear (V2 catalog) ===" -ForegroundColor Yellow
$deadIds = @('deepseek-v4-flash', 'kimi-k2.6', 'mimo-v2.5', 'mimo-v2.5-pro', 'qwen3.7-max')
$scanRoots = @((Join-Path $base '.opencode'), (Join-Path $base 'scripts'), (Join-Path $base 'longloop'), (Join-Path $base 'install.ps1'), (Join-Path $base 'install.sh'), (Join-Path $base 'README.md'))
$hits = @()
foreach ($f in (Get-ChildItem -Path (Join-Path $base '.opencode') -Recurse -File -Include *.md, *.ps1, *.json | Where-Object { $_.Name -notin @('go-catalog.json','T0-static-verify.ps1') })) {
    $t = Get-Content $f.FullName -Raw -Encoding utf8
    foreach ($d in $deadIds) {
        if ($t -cmatch [regex]::Escape($d)) { $hits += "$($f.Name):$d" }
    }
}
# 迁移说明里的「旧→新」映射是合法引用：跳过 Migrat/迁移 小节与含 → 的行
foreach ($f in @('install.ps1','install.sh','README.md')) {
    $inMigration = $false
    foreach ($line in (Get-Content (Join-Path $base $f) -Encoding utf8)) {
        if ($line -match '^#{1,4}\s') { $inMigration = ($line -match 'Migrat|迁移|移行|Migración|Migration') }
        if ($inMigration -or $line -match '→') { continue }
        foreach ($d in $deadIds) { if ($line -cmatch [regex]::Escape($d)) { $hits += "$f`:$d" } }
    }
}
Check "no dead model ids in agents/tests/install/README (hits: $($hits -join ', '))" ($hits.Count -eq 0)

Write-Host "`n=== README core-fact anchor ===" -ForegroundColor Yellow
$readmeEn = Join-Path $base "README.md"
$readmeZh = Join-Path $base "README.zh.md"
if (Test-Path $readmeEn) {
    $en = Get-Content $readmeEn -Raw -Encoding utf8
    Check "README.md asserts 21 agents / 5 commands / 3 skills" ($en -match "21 agents · 5 commands · 3 skills")
} else { Check "README.md exists" $false }
if (Test-Path $readmeZh) {
    $zh = Get-Content $readmeZh -Raw -Encoding utf8
    Check "README.zh.md asserts 21 个 agent / 5 个命令 / 3 个技能" ($zh -match "21 个 agent · 5 个命令 · 3 个技能")
} else { Check "README.zh.md exists" $false }

Write-Host "`n=== 收敛验收口径（§5 声明项）===" -ForegroundColor Yellow
Check "门童 冲突双向（可解析根才开）" ($routerRaw2 -match '两侧 evidence_root 均可解析' -and $routerRaw2 -match '全部条目至少一侧根不可解析 → 不开')
Check "门童 失败归因 unverifiable/unknown" ($routerRaw2 -match 'unverifiable' -and $routerRaw2 -match 'unknown')
Check "门童 pass^k 分母只含 pass" ($routerRaw2 -match 'pass\^k')
foreach ($n in @('旗舰·融合','中级·融合','融合·保底')) {
    $r = Get-Content (Join-Path $agentDir "$n.md") -Raw -Encoding utf8
    Check "$n 产出 evidence_roots 与 parsed" ($r -match 'evidence_roots' -and $r -match 'parsed')
}
Check "旗舰·质检 证书含 unknown 逃生口" ($qaRaw -match 'unknown')
Write-Host "`n=== verify-first 强制委派 ===" -ForegroundColor Yellow
Check "门童 优先派工具人 + 无法委派须记 blockers" ($routerRaw2 -match '优先\*\*派 @工具人' -and $routerRaw2 -match 'failure_type=permission')
Check "门童 exit=denied → blockers" ($routerRaw2 -match 'exit=denied')

Check "旗舰·质检 不再自评（无置信度评分/无通过-打回一句话判定）" ((-not ($qaRaw -match '置信度评分')) -and (-not ($qaRaw -match '输出: 通过 / 有条件通过')))

Write-Host "`n=== 查缺补漏回归（2026-11-30 三路审查）===" -ForegroundColor Yellow
$srvRaw = Get-Content (Join-Path $base 'longloop/server.js') -Raw -Encoding utf8
Check "server.js 拒绝零交付收官（0 done 不得 finished）" ($srvRaw -match '拒绝收官：0 个 done')
Check "server.js 足迹标题匹配放宽（## 执行 t1 可命中）" ($srvRaw -match 'head\[1\]\.match\(new RegExp')
Check "server.js roadmap_update 支持补 repro" ($srvRaw -match 'if \(args\.repro !== undefined\)')
Check "门童 冲突双向按可解析根判定" ($routerRaw2 -match '两侧 evidence_root 均可解析')
Check "门童 路由不再输出 confidence 死字段" (-not ($routerRaw2 -match 'confidence=<'))
Check "融合层不再有 0.7 置信度惩罚" ((Get-Content (Join-Path $agentDir '中级·融合.md') -Raw) -notmatch '0\.7')
Check "质检不再有 85/60 分数阈值" (-not ($qaRaw -match '≥ 85'))
Check "matrix 不再列已删的 置信度评估" ((Get-Content (Join-Path $base '.opencode/tests/agent-protocol-matrix.json') -Raw) -notmatch '置信度评估')
Check "long-loop 识别额度/认证失败并停轮" ((Get-Content (Join-Path $base 'longloop/long-loop.ps1') -Raw) -match 'quota/auth')
$t0Path = $PSCommandPath
$exitLines = @(Get-Content $t0Path | Select-String -Pattern '^exit \(\$fail -gt 0\)$').LineNumber
$exitLine = $exitLines[-1]
$lastCheck = (Get-Content $t0Path | Select-String -Pattern '^Check ' | Select-Object -Last 1).LineNumber
Check "T0 exit 唯一且在最后（无死码）" ($exitLines.Count -eq 1 -and $exitLine -gt $lastCheck)

Write-Host "`n=== execute 缺口封堵（Code Mode 绕行）" -ForegroundColor Yellow
foreach ($n in @('门童','中级·融合','旗舰·融合','前端·总工','融合·保底','残差提取','旗舰·质检')) {
    $r = Get-Content (Join-Path $agentDir "$n.md") -Raw -Encoding utf8
    Check "$n execute=deny（防 Code Mode 绕过 read/shell deny）" ($r -match 'action: execute')
}
Check "门童 trials 口径（交互 3 / 无人值守 1+复验）" ($routerRaw2 -match 'trials=3' -and $routerRaw2 -match 'trials=1 \+ 一次复验')

Write-Host "`n=== 开源卫生（公开面纪律）===" -ForegroundColor Yellow
$t0Path = $PSCommandPath
$repoRoot = Split-Path (Split-Path $scriptDir)
# 1) 未跟踪且未被忽略 = 0（新文件必须先 git add；否则卫生闸看不见、clone 后 git add -A 会带走）
$untracked = @(git -C $repoRoot ls-files --others --exclude-standard 2>$null)
Check "无「未跟踪且未被忽略」文件 (count=$($untracked.Count))" ($untracked.Count -eq 0)
# 2) .git/info/exclude 的每条规则必须在 .gitignore 里也有（它只在本机生效）
$excludeFile = Join-Path $repoRoot '.git/info/exclude'
$gi = Join-Path $repoRoot '.gitignore'
$giText = if (Test-Path $gi) { Get-Content $gi -Raw -Encoding utf8 } else { '' }
$excludeRules = @()
if (Test-Path $excludeFile) { $excludeRules = @(Get-Content $excludeFile | Where-Object { $_ -match '\S' -and $_ -notmatch '^#' }) }
$escaped = @($excludeRules | Where-Object { $giText -notmatch [regex]::Escape($_) })
Check ".git/info/exclude 规则都在 .gitignore (逃逸: $($escaped -join ','))" ($escaped.Count -eq 0)
# 3) 公开面词表：盘符/家目录/内部称呼不得出现在受控文本文件
$wordlist = @('[A-Z]:\\Users\\', '[A-Z]:\\opencode-moa', 'GG[，,。]')
$tracked = @(git -C $repoRoot ls-files 2>$null)
$leaks = @()
foreach ($f in $tracked) {
  if ($f -notmatch '\.(md|json|ps1|sh|js|yml|yaml|txt)$' -and $f -notmatch '^\.githooks/') { continue }
  $fp = Join-Path $repoRoot $f
  if (-not (Test-Path $fp)) { continue }
  $t = Get-Content -LiteralPath $fp -Raw -Encoding utf8 -ErrorAction SilentlyContinue
  if ($t -and ($wordlist | Where-Object { $t -match $_ })) { $leaks += $f }
}
Check "公开面无本机路径/内部称呼 (命中: $($leaks -join ','))" ($leaks.Count -eq 0)
# 4) 提交身份：未推送提交必须用 noreply；已推送只报数（改它要 force push，是维护者的决定）
$unpushed = @(git -C $repoRoot log --format='%ae' 'origin/master..HEAD' 2>$null)
$badMail = @($unpushed | Where-Object { $_ -and $_ -notmatch '@users\.noreply\.github\.com$' })
Check "未推送提交用 noreply 邮箱 (违规: $($badMail -join ','))" ($badMail.Count -eq 0)
# 5) 开源卫生文档在位
foreach ($doc in @('LICENSE','CONTRIBUTING.md','SECURITY.md','CODE_OF_CONDUCT.md','THIRD-PARTY-NOTICES.md','RELEASING.md')) {
  Check "文档在位: $doc" (Test-Path (Join-Path $repoRoot $doc))
}
Write-Host "`n==============================" -ForegroundColor Yellow

Write-Host "`n=== install 内嵌配置与仓库一致（防漂移）===" -ForegroundColor Yellow
$q = [char]39
$repoOc = Get-Content (Join-Path $repoRoot 'opencode.json') -Raw -Encoding utf8 | ConvertFrom-Json
$repoPerm = @($repoOc.permissions).Count
$repoAgents = @($repoOc.agents.PSObject.Properties).Count
$repoModels = @($repoOc.providers.'opencode-go'.models.PSObject.Properties).Count

$psRaw = Get-Content (Join-Path $repoRoot 'install.ps1') -Raw -Encoding utf8
$sm = '$moaConfig = @' + $q + "`n"
$em = $q + '@ | ConvertFrom-Json'
$si = $psRaw.IndexOf($sm); $ei = $psRaw.IndexOf($em)
$psEmb = if ($si -ge 0 -and $ei -gt $si) { $psRaw.Substring($si + $sm.Length, $ei - $si - $sm.Length) } else { '' }
if ($psEmb) {
  $e = $psEmb | ConvertFrom-Json
  $repoRules = @($repoOc.permissions | ForEach-Object { "$($_.action)|$($_.resource)|$($_.effect)" } | Sort-Object)
  $psRules = @($e.permissions | ForEach-Object { "$($_.action)|$($_.resource)|$($_.effect)" } | Sort-Object)
  $d1 = @(Compare-Object $repoRules $psRules | ForEach-Object { "$($_.SideIndicator)$($_.InputObject)" })
  Check "install.ps1 内嵌 permissions 规则与仓库一致 (差异: $($d1 -join '; '))" ($d1.Count -eq 0)
  Check "install.ps1 内嵌 agents 数 = $repoAgents (实 $(@($e.agents.PSObject.Properties).Count))" (@($e.agents.PSObject.Properties).Count -eq $repoAgents)
  Check "install.ps1 内嵌 models 数 = $repoModels (实 $(@($e.providers.'opencode-go'.models.PSObject.Properties).Count))" (@($e.providers.'opencode-go'.models.PSObject.Properties).Count -eq $repoModels)
} else { Check "install.ps1 内嵌配置可提取" $false }

$shRaw = Get-Content (Join-Path $repoRoot 'install.sh') -Raw -Encoding utf8
$sm2 = 'MOA_JSON=' + $q + '{'
$si2 = $shRaw.IndexOf($sm2)
$ei2 = if ($si2 -ge 0) { $shRaw.IndexOf('}' + $q, $si2) } else { -1 }
$shEmb = if ($si2 -ge 0 -and $ei2 -gt $si2) { $shRaw.Substring($si2 + $sm2.Length, $ei2 - $si2 - $sm2.Length) } else { '' }
if ($shEmb) {
  $e2 = ('{' + $shEmb + '}') | ConvertFrom-Json
  $shRules = @($e2.permissions | ForEach-Object { "$($_.action)|$($_.resource)|$($_.effect)" } | Sort-Object)
  $d2 = @(Compare-Object $repoRules $shRules | ForEach-Object { "$($_.SideIndicator)$($_.InputObject)" })
  Check "install.sh 内嵌 permissions 规则与仓库一致 (差异: $($d2 -join '; '))" ($d2.Count -eq 0)
  Check "install.sh 内嵌 agents 数 = $repoAgents (实 $(@($e2.agents.PSObject.Properties).Count))" (@($e2.agents.PSObject.Properties).Count -eq $repoAgents)
  Check "install.sh 内嵌 models 数 = $repoModels (实 $(@($e2.providers.'opencode-go'.models.PSObject.Properties).Count))" (@($e2.providers.'opencode-go'.models.PSObject.Properties).Count -eq $repoModels)
} else { Check "install.sh 内嵌配置可提取" $false }
Check "门童 输出协议合并为单一 ---闸门--- 节（含 stage/pipeline）" ($routerRaw2 -match '只有一个\*\*输出节' -and $routerRaw2 -match '(?m)^stage:' -and $routerRaw2 -match '(?m)^pipeline:')
Write-Host "  PASS: $pass  FAIL: $fail" -ForegroundColor $(if ($fail -eq 0) {'Green'} else {'Red'})
Write-Host "==============================`n" -ForegroundColor Yellow

exit ($fail -gt 0)