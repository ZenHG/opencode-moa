# sync-go-catalog.ps1 — 生成 OpenCode Go 模型目录快照（V2 适配事实源）
# Usage: pwsh scripts/sync-go-catalog.ps1
# 上游: https://opencode.ai/inference/go/v1/models（provider 自身目录，权威）
# 产物: .opencode/tests/go-catalog.json（入库；layer0 只读校验，不联网）
# 失败不写半截文件（先写 TEMP 再 Move-Item -Force）。

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$outPath = Join-Path $repoRoot '.opencode/tests/go-catalog.json'
$source = 'https://opencode.ai/inference/go/v1/models'

try {
    $resp = Invoke-RestMethod -Uri $source -Headers @{ 'User-Agent' = 'opencode-moa' } -TimeoutSec 30
} catch {
    Write-Host "FAIL: 拉取模型目录失败: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

if (-not $resp.data -or $resp.data.Count -eq 0) {
    Write-Host "FAIL: 模型目录为空或结构异常" -ForegroundColor Red
    exit 1
}

$uniqueIds = @($resp.data.id | Sort-Object -Unique).Count
if ($uniqueIds -ne $resp.data.Count) {
    Write-Host "FAIL: 目录存在重复 id（$($resp.data.Count) 条 / $uniqueIds 个唯一），拒绝写入" -ForegroundColor Red
    exit 1
}

$models = [ordered]@{}
foreach ($m in ($resp.data | Sort-Object id)) {
    $effort = @()
    if ($m.capabilities.reasoning.effort) {
        $effort = @($m.capabilities.reasoning.effort | ForEach-Object { [string]$_ })
    }
    $monthly = [ordered]@{ go = $null; 'go-plus' = $null; 'go-teams' = $null }
    if ($m.go.monthly_usage) {
        $monthly.go = $m.go.monthly_usage.go
        $monthly.'go-plus' = $m.go.monthly_usage.'go-plus'
        $monthly.'go-teams' = $m.go.monthly_usage.'go-teams'
    }
    $models[$m.id] = [ordered]@{
        name        = [string]$m.name
        limit       = [ordered]@{ context = $m.limit.context; output = $m.limit.output }
        tools       = [bool]$m.capabilities.tools.supported
        temperature = [bool]$m.capabilities.temperature
        effort      = $effort
        monthly     = $monthly
    }
}

$doc = [ordered]@{
    fetched = (Get-Date -Format 'yyyy-MM-dd')
    source  = $source
    models  = $models
}

$json = $doc | ConvertTo-Json -Depth 8
$tmp = Join-Path $env:TEMP "go-catalog-$([guid]::NewGuid().ToString('N')).json"
Set-Content -LiteralPath $tmp -Value $json -Encoding utf8
Move-Item -LiteralPath $tmp -Destination $outPath -Force

Write-Host "OK: $($models.Count) models -> $(Split-Path -Leaf $outPath)" -ForegroundColor Green