$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$fixtureRoot = Join-Path $PSScriptRoot "fixtures/keyword-pool"
$scriptPath = Join-Path $repoRoot "scripts/extract-keyword-pool.ps1"

if (-not (Test-Path $scriptPath)) {
    throw "Missing extractor script at $scriptPath"
}

$json = & $scriptPath -RepositoryRoot $fixtureRoot -AsJson
$result = $json | ConvertFrom-Json

$expectedKeywords = @(
    "build cache",
    "cache invalidation",
    "incremental build",
    "knowledge state refresh",
    "method sync"
)

if ($result.scanned_files -ne 4) {
    throw "Expected 4 scanned files, got $($result.scanned_files)"
}

if ($result.active_files -ne 2) {
    throw "Expected 2 active files, got $($result.active_files)"
}

if ($result.keyword_count -ne $expectedKeywords.Count) {
    throw "Expected $($expectedKeywords.Count) unique keywords, got $($result.keyword_count)"
}

$actualKeywords = @($result.keywords)
$actualJoined = (@($actualKeywords | Sort-Object) -join "|")
$expectedJoined = (@($expectedKeywords | Sort-Object) -join "|")
if ($actualJoined -ne $expectedJoined) {
    throw "Unexpected keyword set: $($actualKeywords -join ', ')"
}

Write-Output "keyword extraction test passed"
