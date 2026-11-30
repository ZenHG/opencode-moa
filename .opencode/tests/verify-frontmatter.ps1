# verify-frontmatter.ps1 — agent frontmatter 语法与 variant 断言（0 token；管语法+variant，一致性归 T0 expectedModels）
# Usage: pwsh .opencode/tests/verify-frontmatter.ps1
param(
    [string]$AgentsDir = (Join-Path $PSScriptRoot '..\..\.opencode\agents')
)
$ErrorActionPreference = 'Stop'
$fail = 0
$count = 0

$repoRoot = Split-Path (Split-Path $AgentsDir)
$oc = Get-Content (Join-Path $repoRoot 'opencode.json') -Raw -Encoding utf8 | ConvertFrom-Json
$catalogPath = Join-Path $repoRoot '.opencode/tests/go-catalog.json'
$catalog = if (Test-Path $catalogPath) { Get-Content $catalogPath -Raw -Encoding utf8 | ConvertFrom-Json } else { $null }

function Get-ModelMeta([string]$modelRef) {
    $parts = $modelRef -split '#'
    $ids = $parts[0] -split '/'
    $modelId = $ids[1]
    $variant = if ($parts.Count -gt 1) { $parts[1] } else { $null }
    $entry = $oc.providers.'opencode-go'.models.$modelId
    return [pscustomobject]@{ ModelId = $modelId; Variant = $variant; Entry = $entry }
}

Get-ChildItem $AgentsDir -Filter *.md | Sort-Object Name | ForEach-Object {
    $count++
    $text = Get-Content $_.FullName -Raw -Encoding utf8
    if ($text -notmatch '(?s)\A---\r?\n(.*?)\r?\n---') {
        Write-Host "FAIL $($_.Name) : 缺 frontmatter" -ForegroundColor Red
        $fail++
        return
    }
    $fm = $Matches[1]
    $model = [regex]::Match($fm, '(?m)^model:\s*(\S+)').Groups[1].Value
    if (-not $model) {
        Write-Host "FAIL $($_.Name) : 缺 model" -ForegroundColor Red; $fail++
    }
    elseif ($model -notmatch '^[^/\s]+/[^/\s]+(#[\w.\-]+)?$') {
        Write-Host "FAIL $($_.Name) : model 格式非法（须 provider/model 或 provider/model#variant）: $model" -ForegroundColor Red; $fail++
    }
    else {
        $meta = Get-ModelMeta $model
        if (-not $meta.Entry) {
            Write-Host "FAIL $($_.Name) : model 未在 providers.opencode-go.models 声明: $($meta.ModelId)" -ForegroundColor Red; $fail++
        }
        else {
            if ($meta.Variant) {
                $v = @($meta.Entry.variants | Where-Object { $_.id -eq $meta.Variant })
                if ($v.Count -ne 1) {
                    Write-Host "FAIL $($_.Name) : variant 不存在: $($meta.Variant)（模型 $($meta.ModelId)）" -ForegroundColor Red; $fail++
                }
                elseif ($catalog) {
                    $cm = $catalog.models.($meta.ModelId)
                    $settings = $v[0].settings
                    if ($settings.temperature -and -not $cm.temperature) {
                        Write-Host "FAIL $($_.Name) : 模型 $($meta.ModelId) 不支持 temperature，variant 不得带温度" -ForegroundColor Red; $fail++
                    }
                    if ($settings.reasoningEffort) {
                        $efforts = @($cm.effort)
                        if ($efforts.Count -eq 0) {
                            Write-Host "FAIL $($_.Name) : 模型 $($meta.ModelId) 不支持 reasoningEffort，variant 不得带档位" -ForegroundColor Red; $fail++
                        }
                        elseif ($efforts -notcontains $settings.reasoningEffort) {
                            Write-Host "FAIL $($_.Name) : 档位非法 $($settings.reasoningEffort)（模型 $($meta.ModelId) 支持: $($efforts -join '/')）" -ForegroundColor Red; $fail++
                        }
                    }
                }
            }
            elseif (@($meta.Entry.variants).Count -gt 0) {
                Write-Host "WARN $($_.Name) : 未指定 variant，将用模型默认（非错误）" -ForegroundColor Yellow
            }
        }
    }
    if ($fm -match '(?m)^temperature:') {
        Write-Host "FAIL $($_.Name) : V2 不再由 agent 承载 temperature（须进 variant）" -ForegroundColor Red; $fail++
    }
    if ($fm -match '(?m)^reasoningEffort:') {
        Write-Host "FAIL $($_.Name) : V2 不再由 agent 承载 reasoningEffort（须进 variant）" -ForegroundColor Red; $fail++
    }
    if ($fm -match '(?m)^permission:') {
        Write-Host "FAIL $($_.Name) : 用 permissions 数组，不是 permission 映射" -ForegroundColor Red; $fail++
    }
    $permBlock = [regex]::Match($fm, '(?ms)^permissions:\s*\r?\n(.*)\z').Groups[1].Value
    if (-not $permBlock) {
        Write-Host "FAIL $($_.Name) : 缺 permissions 数组" -ForegroundColor Red; $fail++
    }
    else {
        $actions = @([regex]::Matches($permBlock, 'action:\s*(\S+)') | ForEach-Object { $_.Groups[1].Value })
        $effects = @([regex]::Matches($permBlock, 'effect:\s*(\S+)') | ForEach-Object { $_.Groups[1].Value })
        if ($actions.Count -eq 0 -or $actions.Count -ne $effects.Count) {
            Write-Host "FAIL $($_.Name) : permissions 每项须含 action/resource/effect（数量不匹配）" -ForegroundColor Red; $fail++
        }
    }
    $hidden = [regex]::Match($fm, '(?m)^hidden:\s*(\S+)')
    if ($hidden.Success -and $hidden.Groups[1].Value -notin @('true', 'false')) {
        Write-Host "FAIL $($_.Name) : hidden 非布尔: $($hidden.Groups[1].Value)" -ForegroundColor Red; $fail++
    }
}
if ($fail -gt 0) { Write-Host "verify-frontmatter: $fail 处失败（$count agents）" -ForegroundColor Red; exit 1 }
Write-Host "verify-frontmatter: 全部通过（$count agents）" -ForegroundColor Green