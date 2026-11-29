# Studio 스크립트 사본 만들기 (2026-11-17)
# Studio에서 "Save to File As..."로 저장한 .rbxlx(XML) 파일을 읽어, 스크립트 원문을 저장소 studio-snapshot/ 폴더에 씁니다.
# Studio에는 아무것도 하지 않고, AI 컨텍스트로 원문을 옮기지 않으므로 빠르고 저렴합니다.
#
# 사용법(PowerShell):
#   powershell -ExecutionPolicy Bypass -File tools\studio-snapshot\export.ps1 -PlaceFile "C:\ProjectMSThird\Copy\snapshot.rbxlx"
#
# 제외: ServerStorage.ProjectMSThirdBackups(옛 백업), Part_Icles(재배포 금지 라이선스), RBX_ANIMSAVES(애니메이션 키프레임 저장).
# .rbxlx / .rbxl 파일 자체는 .gitignore로 올리지 않습니다.

param(
    [Parameter(Mandatory = $true)]
    [string]$PlaceFile,
    [string]$OutputFolder = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) "studio-snapshot")
)

$ErrorActionPreference = "Stop"

# 1. 설정 -------------------------------------------------------------------
$ScriptClasses = @{
    "Script"       = "server"
    "LocalScript"  = "client"
    "ModuleScript" = "module"
}
$ExcludedAncestorNames = @("ProjectMSThirdBackups", "Part_Icles", "RBX_ANIMSAVES")
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

# 2. 보조 함수 ---------------------------------------------------------------

# Item의 Name 속성(없으면 class 이름)
function Get-ItemName([System.Xml.XmlElement]$item) {
    $nameNode = $item.SelectSingleNode("Properties/string[@name='Name']")
    if ($nameNode -and $nameNode.InnerText) {
        return $nameNode.InnerText
    }
    return $item.GetAttribute("class")
}

# 파일 이름으로 쓸 수 없는 글자를 바꿉니다(한글은 그대로 둡니다).
function Get-SafeName([string]$name) {
    $invalid = [System.IO.Path]::GetInvalidFileNameChars() + [char[]]@('/', '\')
    $safe = $name
    foreach ($character in $invalid) {
        $safe = $safe.Replace([string]$character, "_")
    }
    $safe = $safe.Trim().TrimEnd(".")
    if ($safe -eq "") {
        return "_"
    }
    return $safe
}

function Get-Sha256([string]$text) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $hash = $sha.ComputeHash($Utf8NoBom.GetBytes($text))
    return ([System.BitConverter]::ToString($hash)).Replace("-", "").Substring(0, 16).ToLower()
}

# 3. 읽기 -------------------------------------------------------------------
if (-not (Test-Path $PlaceFile)) {
    throw "파일이 없습니다: $PlaceFile"
}
if ([System.IO.Path]::GetExtension($PlaceFile).ToLower() -ne ".rbxlx") {
    throw ".rbxlx(XML) 파일만 읽습니다. Studio에서 File > Save to File As... 로 .rbxlx를 고르세요."
}
$placeInfo = Get-Item $PlaceFile
Write-Host "읽는 중: $PlaceFile ($([math]::Round($placeInfo.Length / 1MB, 1)) MB)"
$document = New-Object System.Xml.XmlDocument
$document.PreserveWhitespace = $true
$document.Load($PlaceFile)

# 4. 스크립트 모으기 ----------------------------------------------------------
$entries = New-Object System.Collections.Generic.List[object]
$counter = @{ skipped = 0 }

function Visit-Item([System.Xml.XmlElement]$item, [string[]]$pathParts, [bool]$excluded) {
    $name = Get-ItemName $item
    $className = $item.GetAttribute("class")
    $isExcluded = $excluded -or ($ExcludedAncestorNames -contains $name)
    $currentPath = $pathParts + @($name)

    if ($ScriptClasses.ContainsKey($className)) {
        if ($isExcluded) {
            $counter.skipped++
        } else {
            $sourceNode = $item.SelectSingleNode("Properties/ProtectedString[@name='Source']")
            $source = if ($sourceNode) { $sourceNode.InnerText } else { "" }
            $disabledNode = $item.SelectSingleNode("Properties/bool[@name='Disabled']")
            $entries.Add([pscustomobject]@{
                Path     = ($currentPath -join ".")
                Parts    = $currentPath
                Kind     = $ScriptClasses[$className]
                Disabled = ($disabledNode -and $disabledNode.InnerText -eq "true")
                Source   = $source
            })
        }
    }
    foreach ($child in $item.SelectNodes("Item")) {
        Visit-Item $child $currentPath $isExcluded
    }
}

foreach ($topItem in $document.DocumentElement.SelectNodes("Item")) {
    Visit-Item $topItem @() $false
}

# 5. 쓰기 (지난 사본은 지우고 새로 씀: 지워진 스크립트가 남지 않게) ------------
if (Test-Path $OutputFolder) {
    Get-ChildItem $OutputFolder -Recurse -File -Filter "*.lua" | Remove-Item -Force
}
New-Item -ItemType Directory -Force $OutputFolder | Out-Null

$usedPaths = @{}
$manifestRows = New-Object System.Collections.Generic.List[string]
foreach ($entry in ($entries | Sort-Object Path)) {
    $folderParts = $entry.Parts[0..($entry.Parts.Count - 2)] | ForEach-Object { Get-SafeName $_ }
    $fileBase = (Get-SafeName $entry.Parts[-1]) + "." + $entry.Kind
    $folderPath = if ($folderParts.Count -gt 0) { Join-Path $OutputFolder ($folderParts -join [System.IO.Path]::DirectorySeparatorChar) } else { $OutputFolder }
    $filePath = Join-Path $folderPath ($fileBase + ".lua")
    # 같은 이름 형제가 있으면 번호를 붙입니다.
    $suffix = 2
    while ($usedPaths.ContainsKey($filePath.ToLower())) {
        $filePath = Join-Path $folderPath ($fileBase + "_" + $suffix + ".lua")
        $suffix++
    }
    $usedPaths[$filePath.ToLower()] = $true
    New-Item -ItemType Directory -Force $folderPath | Out-Null
    [System.IO.File]::WriteAllText($filePath, $entry.Source, $Utf8NoBom)
    $relative = $filePath.Substring($OutputFolder.Length + 1).Replace("\", "/")
    $disabledText = if ($entry.Disabled) { " (Disabled)" } else { "" }
    $manifestRows.Add("| ``$($entry.Path)``$disabledText | $($entry.Kind) | $($entry.Source.Length) | $(Get-Sha256 $entry.Source) | [$relative]($relative) |")
}

# 6. 목록 -------------------------------------------------------------------
$now = Get-Date -Format "yyyy-MM-dd HH:mm"
$manifest = @(
    "# Studio 스크립트 사본"
    ""
    "- 만든 때: $now (KST, 이 컴퓨터 시계)"
    "- 원본 파일: ``$([System.IO.Path]::GetFileName($PlaceFile))`` (수정 시각 $($placeInfo.LastWriteTime.ToString('yyyy-MM-dd HH:mm')))"
    "- 스크립트 $($entries.Count)개, 제외 $($counter.skipped)개(ProjectMSThirdBackups·Part_Icles·RBX_ANIMSAVES)"
    "- 도구: ``tools/studio-snapshot/export.ps1``, 규칙: ``AGENTS.md`` 'Studio 사본' 절"
    "- 이 폴더는 **읽기용 사본**입니다. 고쳐도 Studio에 반영되지 않습니다. 진실의 원천은 Studio Place 122289987934213입니다."
    ""
    "| 경로 | 종류 | 글자 수 | 지문 | 파일 |"
    "| --- | --- | ---: | --- | --- |"
) + $manifestRows
[System.IO.File]::WriteAllText((Join-Path $OutputFolder "MANIFEST.md"), ($manifest -join "`n") + "`n", $Utf8NoBom)

Write-Host "완료: 스크립트 $($entries.Count)개 → $OutputFolder (제외 $($counter.skipped)개)"
