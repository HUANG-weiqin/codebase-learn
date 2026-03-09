param(
    [Parameter()]
    [string]$RepositoryRoot = ".",

    [Parameter()]
    [switch]$AsJson
)

$ErrorActionPreference = "Stop"

function Get-FrontmatterMetadata {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    $reader = [System.IO.StreamReader]::new($Path)
    try {
        $firstLine = $reader.ReadLine()
        if ($null -eq $firstLine -or $firstLine.Trim() -ne "---") {
            return $null
        }

        $metadata = @{}

        while (-not $reader.EndOfStream) {
            $line = $reader.ReadLine()
            if ($line.Trim() -eq "---") {
                break
            }

            $match = [regex]::Match($line, '^\s*([A-Za-z_][A-Za-z0-9_]*)\s*:\s*(.*)\s*$')
            if ($match.Success) {
                $metadata[$match.Groups[1].Value] = $match.Groups[2].Value.Trim()
            }
        }

        return $metadata
    }
    finally {
        $reader.Dispose()
    }
}

function Get-KeywordsFromFrontmatterValue {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Value
    )

    $trimmed = $Value.Trim()
    if (-not ($trimmed.StartsWith("[") -and $trimmed.EndsWith("]"))) {
        return @()
    }

    $inner = $trimmed.Substring(1, $trimmed.Length - 2).Trim()
    if ([string]::IsNullOrWhiteSpace($inner)) {
        return @()
    }

    $items = New-Object System.Collections.Generic.List[string]
    foreach ($part in ($inner -split ',')) {
        $keyword = $part.Trim().Trim("'`"")
        if (-not [string]::IsNullOrWhiteSpace($keyword)) {
            $items.Add($keyword)
        }
    }

    return $items
}

$rootPath = [System.IO.Path]::GetFullPath($RepositoryRoot)
$candidateFiles = New-Object System.Collections.Generic.List[System.IO.FileInfo]

foreach ($target in @(
    @{ RelativeDir = ".codebase-experience\knowledge"; Pattern = "K-*.md" },
    @{ RelativeDir = ".codebase-experience\methods"; Pattern = "M-*.md" }
)) {
    $fullDir = Join-Path $rootPath $target.RelativeDir
    if (-not (Test-Path $fullDir)) {
        continue
    }

    foreach ($file in Get-ChildItem -Path $fullDir -Filter $target.Pattern -File -ErrorAction SilentlyContinue) {
        $candidateFiles.Add($file)
    }
}

$keywordSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
$activeFiles = 0

foreach ($file in $candidateFiles) {
    $metadata = Get-FrontmatterMetadata -Path $file.FullName
    if ($null -eq $metadata) {
        continue
    }

    if (-not $metadata.ContainsKey("state") -or $metadata["state"] -ne "active") {
        continue
    }

    $activeFiles++

    if ($metadata.ContainsKey("keywords")) {
        foreach ($keyword in (Get-KeywordsFromFrontmatterValue -Value $metadata["keywords"])) {
            [void]$keywordSet.Add($keyword)
        }
    }
}

$keywords = @($keywordSet | Sort-Object)
$result = [ordered]@{
    repository_root = $rootPath
    scanned_files = $candidateFiles.Count
    active_files = $activeFiles
    keyword_count = $keywords.Count
    keywords = $keywords
}

if ($AsJson) {
    $result | ConvertTo-Json -Depth 3
}
else {
    $keywords
}
