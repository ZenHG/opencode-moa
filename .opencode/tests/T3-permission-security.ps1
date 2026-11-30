# T3-permission-security.ps1 — 权限安全语义级回归测试 (0 token)
# 用 opencode V2 权限语义 (Test-CmdPattern) 验证 shell 规则的实际匹配行为，
# 覆盖 T0 字符串断言做不到的形态: 命令+参数组合、`cmd *` 尾部特判、平台命令别名。
# 断言基线 = 白名单单源全局版 (opencode.json 全局 permissions 数组, action=shell):
#   16 allow (git status/diff/log、grep/rg/Select-String、ls/Get-ChildItem、Get-Content、
#             cd、npm run、pwsh .opencode/tests/*、*$env:TEMP*/*$env:TMP*/*/tmp/*) + 5 ask (rm/del/Remove-Item/rd/rmdir, 删除前询问用户)
#   + "*": "ask" 兜底; 执行层 frontmatter 无 bash 段。
# Usage: pwsh .opencode/tests/T3-permission-security.ps1

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$base = Split-Path (Split-Path $scriptDir)
$configPath = Join-Path $base "opencode.json"

$pass = 0; $fail = 0

function Check($name, $ok) {
    if ($ok) { $script:pass++; Write-Host "  [PASS] $name" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $name" -ForegroundColor Red }
}

# 复刻 opencode Wildcard.match 语义: * -> .*, `cmd *` 结尾特判为 ( .*)?, 大小写敏感, \ -> /
function Test-CmdPattern([string]$pattern, [string]$cmd) {
    $p = $pattern.Replace('\', '/')
    $tailOptional = $false
    if ($p -match ' \*$') {
        $p = $p.Substring(0, $p.Length - 2)
        $tailOptional = $true
    }
    $p = [regex]::Escape($p).Replace('\*', '.*')
    if ($tailOptional) { $p += '( .*)?' }
    return ($cmd -cmatch "^$p$")
}

$config = Get-Content $configPath -Raw -Encoding utf8 | ConvertFrom-Json
# V2：权限是有序数组，取 action=shell 的规则；最后匹配生效，无匹配 = ask 兜底
$shellRules = @()
foreach ($r in $config.permissions) {
    if ($r.action -eq 'shell') { $shellRules += [pscustomobject]@{ Pattern = $r.resource; Action = $r.effect } }
}

# 最后一条匹配规则生效 (同 opencode evaluate 的 findLast); 无匹配返回 $null = ask 兜底
function Action-For([string]$cmd) {
    $hit = $null
    foreach ($r in $shellRules) {
        if (Test-CmdPattern $r.Pattern $cmd) { $hit = $r.Action }
    }
    return $hit
}

Write-Host "`n=== A1: 破坏性命令不得被 allow (ask/deny 均可) ===" -ForegroundColor Yellow
$destructive = @("git push", "git push -f origin main", "git reset --hard HEAD~1",
    "git clean -fd", "git clean -fdx", "git commit -m x", "git commit --amend")
foreach ($cmd in $destructive) {
    Check "不 allow '$cmd'" ((Action-For $cmd) -ne "allow")
}

Write-Host "`n=== A2: 破坏性删除命令必须 ask/deny (不得 allow) ===" -ForegroundColor Yellow
$delCases = @{
    "rm -rf dist" = "deny"; "rm file.txt" = "ask"; "del /q file.txt" = "ask"
    "Remove-Item -Recurse -Force dist" = "ask"; "rd /s /q dist" = "ask"; "rmdir /s /q dist" = "ask"
}
foreach ($cmd in $delCases.Keys) {
    Check "'$cmd' → $($delCases[$cmd])" ((Action-For $cmd) -eq $delCases[$cmd])
}

Write-Host "`n=== A3: 白名单正向命中 (安全读/构建/测试命令) ===" -ForegroundColor Yellow
$safe = @{
    "git status --porcelain" = "allow"; "git diff HEAD~1" = "allow"; "git log --oneline -5" = "allow"
    "grep -r foo src" = "allow"; "rg -l bar" = "allow"; "Select-String -Path a.ps1 -Pattern x" = "allow"
    "ls -la" = "allow"; "Get-ChildItem -Recurse" = "allow"; "Get-Content README.md" = "allow"
    "cd src" = "allow"; "npm run build" = "allow"; "pwsh .opencode/tests/run-all.ps1" = "allow"
}
foreach ($k in $safe.Keys) {
    Check "allow '$k'" ((Action-For $k) -eq $safe[$k])
}

Write-Host "`n=== A4: `cmd *` 尾部特判 — 裸命令也匹配 ===" -ForegroundColor Yellow
foreach ($cmd in @("git status", "git diff", "git log", "ls", "cd", "grep", "rg", "rm")) {
    $expect = if ($cmd -eq "rm") { "ask" } else { "allow" }
    Check "裸 '$cmd' → $expect" ((Action-For $cmd) -eq $expect)
}

Write-Host "`n=== A5: cat 不得 allow (防绕过 read 的 *.env deny) ===" -ForegroundColor Yellow
foreach ($cmd in @("cat .env", "cat config.env", "cat > file.txt")) {
    Check "不 allow '$cmd'" ((Action-For $cmd) -ne "allow")
}

Write-Host "`n=== A6: 未知命令回落 ask (兜底 shell `*` 存在) ===" -ForegroundColor Yellow
$fallback = $shellRules | Where-Object { $_.Pattern -eq "*" -and $_.Action -eq "ask" }
Check '全局 shell "*": ask 兜底存在' ($null -ne $fallback)
foreach ($cmd in @("curl -s https://x", "python script.py", "powershell -c x", "terraform apply", "winget install x")) {
    Check "未知命令 '$cmd' → ask" ((Action-For $cmd) -eq "ask")
}

Write-Host "`n=== A7: 灾难性命令 deny 兜底 (不可被 allow 覆盖) ===" -ForegroundColor Yellow
$catastrophic = @("git push origin main", "git push -f origin main", "git reset --hard HEAD~1",
    "git clean -fdx", "rm -rf /", "rm -fr dist", "format C:", "shutdown /s")
foreach ($cmd in $catastrophic) {
    Check "deny '$cmd'" ((Action-For $cmd) -eq "deny")
}

Write-Host "`n=== A8: 已知缺口（护栏非边界）===" -ForegroundColor Yellow
# 整串通配无法识别链式命令：`git status *` 会匹配 `git status; rm -rf x`。
# 这里把现状钉成断言，防止有人误以为白名单是安全边界；若将来引入命令解析器，此断言需同步更新。
Check "链式命令仍可穿过 allow（已知限制，文档已声明）" ((Action-For "git status --porcelain; rm -rf dist") -eq "allow")
Check "npm run 任意脚本已降级（不再 allow）" ((Action-For "npm run deploy") -ne "allow")

Write-Host "`n==============================" -ForegroundColor Yellow
Write-Host "  PASS: $pass  FAIL: $fail" -ForegroundColor $(if ($fail -eq 0) {'Green'} else {'Red'})
Write-Host "==============================`n" -ForegroundColor Yellow

exit ($fail -gt 0)
