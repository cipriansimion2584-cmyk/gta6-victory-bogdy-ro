param(
    [string]$Version = "v2.4-ro1.19",
    [string]$PortSourceDir = "D:\Games\victory-bogdy",
    [string]$TranslationRepoDir = "D:\Games\GTA6-RO-Story\gta6-ro"
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$DistDir = Join-Path $RepoRoot "dist"
$StageDir = Join-Path $DistDir "stage_$Version"
$ZipName = "VIctoryBogdy-V2.4-RO-$Version.zip"
$ZipPath = Join-Path $DistDir $ZipName

if (-not (Test-Path -LiteralPath (Join-Path $PortSourceDir "victory-amd.exe") -PathType Leaf)) {
    throw "Nu am gasit victory-amd.exe in: $PortSourceDir"
}
$DllSrc = Join-Path $TranslationRepoDir "target\release\winmm.dll"
$TrSrc = Join-Path $TranslationRepoDir "tr_yama"
if (-not (Test-Path -LiteralPath $DllSrc -PathType Leaf)) {
    throw "Nu am gasit winmm.dll in: $DllSrc"
}
if (-not (Test-Path -LiteralPath $TrSrc -PathType Container)) {
    throw "Nu am gasit folderul tr_yama in: $TrSrc"
}

if (Test-Path -LiteralPath $StageDir) { Remove-Item -LiteralPath $StageDir -Recurse -Force }
if (Test-Path -LiteralPath $ZipPath) { Remove-Item -LiteralPath $ZipPath -Force }
New-Item -ItemType Directory -Path $StageDir -Force | Out-Null

# 1. Copy clean runtime binaries, SDKs, static shaders & cleaned mods from local victory-bogdy
$portDirs = @("D3D12", "fsr", "xess", "shader-replace", "shader-replace-amd", "mods")
foreach ($d in $portDirs) {
    $srcD = Join-Path $PortSourceDir $d
    if (Test-Path -LiteralPath $srcD -PathType Container) {
        Copy-Item -LiteralPath $srcD -Destination $StageDir -Recurse -Force
    }
}
foreach ($bin in @("victory-amd.exe", "SDL3.dll")) {
    Copy-Item -LiteralPath (Join-Path $PortSourceDir $bin) -Destination (Join-Path $StageDir $bin) -Force
}

# Remove personal/session state & logs inside mods\
Get-ChildItem -Path (Join-Path $StageDir "mods") -Recurse -File -Force | Where-Object {
    $_.Extension -ieq ".log" -or $_.Name -in @("restore_point.ini", "state.ini")
} | Remove-Item -Force

# 2. Copy repository scripts, launchers, docs, licenses (clean fresh-install state)
foreach ($d in @("scripts", "licenses", "linux")) {
    Copy-Item -LiteralPath (Join-Path $RepoRoot $d) -Destination $StageDir -Recurse -Force
}
# Do not ship the maintainer's packager script inside end-user ZIP
$pkgScript = Join-Path $StageDir "scripts\package_release.ps1"
if (Test-Path -LiteralPath $pkgScript) { Remove-Item -LiteralPath $pkgScript -Force }

foreach ($f in @("JOACA.cmd", "PREGATESTE.cmd", "PLAY.cmd", "JUGAR.cmd", "PREPARAR.cmd", "bindings.ini", "build-info.json", "LICENSE", "NOTICE.md", "SDL3-LICENSE.txt", "README.md")) {
    Copy-Item -LiteralPath (Join-Path $RepoRoot $f) -Destination (Join-Path $StageDir $f) -Force
}

# 3. Bundle physical GTA6-RO translation files (winmm.dll + tr_yama TSVs)
Copy-Item -LiteralPath $DllSrc -Destination (Join-Path $StageDir "winmm.dll") -Force
$StageTr = Join-Path $StageDir "tr_yama"
New-Item -ItemType Directory -Path $StageTr -Force | Out-Null
Copy-Item -Path (Join-Path $TrSrc "[0-9][0-9]_*.tsv") -Destination $StageTr -Force
$iniSrc = Join-Path $TrSrc "tr_yama.ini"
if (Test-Path -LiteralPath $iniSrc -PathType Leaf) {
    Copy-Item -LiteralPath $iniSrc -Destination (Join-Path $StageTr "tr_yama.ini") -Force
}

# 4. Strict fresh-install hygiene guard (NO game-folder.txt, NO dumps, NO logs, NO saves/compiled cache, NO personal wrappers)
$forbidden = Get-ChildItem -Path $StageDir -Recurse -File -Force | Where-Object {
    $_.Name -match '^(game-folder\.txt|dump_en\.tsv|full_en\.tsv|restore_point\.ini|state\.ini|GTA6-VictoryBogdy-.*\.exe)$|\.log$'
}
if ($forbidden) {
    $names = ($forbidden | Select-Object -ExpandProperty FullName) -join ', '
    Remove-Item -LiteralPath $StageDir -Recurse -Force
    throw "Hygiene guard failed; forbidden file(s) present: $names"
}

# Verify expected TSV count
$tsvCount = (Get-ChildItem -LiteralPath $StageTr -Filter "*.tsv" -File).Count
if ($tsvCount -ne 7) {
    throw "Expected 7 TSV files in tr_yama, found $tsvCount"
}

Compress-Archive -Path "$StageDir\*" -DestinationPath $ZipPath -CompressionLevel Optimal
Remove-Item -LiteralPath $StageDir -Recurse -Force

$zipHash = (Get-FileHash -LiteralPath $ZipPath -Algorithm SHA256).Hash.ToLower()
$shaFile = "$ZipPath.sha256"
"$zipHash  $ZipName" | Set-Content -LiteralPath $shaFile -Encoding ascii
$zipSizeMB = [math]::Round((Get-Item -LiteralPath $ZipPath).Length / 1MB, 2)
Write-Host "Built: $ZipPath ($zipSizeMB MB)"
Write-Host "SHA256: $zipHash"
