# HISTORY.md 월별 보관 (2026-11-17)
# 지난달 기록("## YYYY-MM-..."로 시작하는 절)을 docs/history/HISTORY_YYYY-MM.md로 옮기고,
# HISTORY.md에는 머리말 + "지난달 요약" 자리만 남깁니다. 요약 글은 작업한 에이전트가 직접 씁니다.
#
# 사용법(PowerShell, 저장소 루트에서):
#   powershell -ExecutionPolicy Bypass -File tools\history-archive\archive.ps1 -Month 2026-11
#
# 같은 달 보관 파일이 이미 있으면 뒤에 덧붙입니다(덮어쓰지 않음).

param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern("^\d{4}-\d{2}$")]
    [string]$Month,
    [string]$RepoRoot = (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))
)

$ErrorActionPreference = "Stop"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

$historyPath = Join-Path $RepoRoot "HISTORY.md"
$archiveFolder = Join-Path $RepoRoot "docs\history"
$archivePath = Join-Path $archiveFolder "HISTORY_$Month.md"

$lines = [System.IO.File]::ReadAllLines($historyPath, $Utf8NoBom)

# 절 나누기: 첫 "## " 앞은 머리말, 이후는 "## "마다 한 절
$header = New-Object System.Collections.Generic.List[string]
$sections = New-Object System.Collections.Generic.List[object]
$current = $null
foreach ($line in $lines) {
    if ($line.StartsWith("## ")) {
        $current = [pscustomobject]@{ Title = $line; Lines = (New-Object System.Collections.Generic.List[string]) }
        $sections.Add($current)
    }
    if ($null -eq $current) {
        $header.Add($line)
    } else {
        $current.Lines.Add($line)
    }
}

$moving = @($sections | Where-Object { $_.Title -match ("^## " + [regex]::Escape($Month) + "-") })
$keeping = @($sections | Where-Object { $_.Title -notmatch ("^## " + [regex]::Escape($Month) + "-") })
if ($moving.Count -eq 0) {
    Write-Host "옮길 $Month 기록이 없습니다."
    exit 0
}

# 보관 파일 쓰기(있으면 덧붙임)
New-Item -ItemType Directory -Force $archiveFolder | Out-Null
$archiveLines = New-Object System.Collections.Generic.List[string]
if (-not (Test-Path $archivePath)) {
    $archiveLines.Add("# 작업 기록 보관 — $Month")
    $archiveLines.Add("")
    $archiveLines.Add("HISTORY.md에서 옮긴 원문입니다(tools/history-archive/archive.ps1). 요약은 HISTORY.md 맨 위 '지난달 요약'에 있습니다.")
    $archiveLines.Add("")
}
foreach ($section in $moving) {
    $archiveLines.AddRange($section.Lines)
}
$existing = if (Test-Path $archivePath) { [System.IO.File]::ReadAllText($archivePath, $Utf8NoBom) } else { "" }
[System.IO.File]::WriteAllText($archivePath, $existing + (($archiveLines -join "`n").TrimEnd() + "`n"), $Utf8NoBom)

# HISTORY.md 다시 쓰기: 머리말 + 요약 자리 + 남은 절
$newLines = New-Object System.Collections.Generic.List[string]
$newLines.AddRange($header)
$newLines.Add("## $Month 요약 (보관됨)")
$newLines.Add("- 원문: [docs/history/HISTORY_$Month.md](docs/history/HISTORY_$Month.md) ($($moving.Count)개 절)")
$newLines.Add("- (요약 작성 필요: 이 달에 바뀐 큰 것 5~10줄 — 게임 구조, 결정, 미검증으로 남은 것)")
$newLines.Add("")
foreach ($section in $keeping) {
    $newLines.AddRange($section.Lines)
}
[System.IO.File]::WriteAllText($historyPath, (($newLines -join "`n").TrimEnd() + "`n"), $Utf8NoBom)

Write-Host "완료: $($moving.Count)개 절 → $archivePath, HISTORY.md에 남은 절 $($keeping.Count)개"
