$__extractedFunctionName = 'Find-BackupDockerSourcePathInWorkspace'
$__extractedCommandName = 'Find-BackupDockerSourcePathInWorkspace'
$__extractedScriptPath = $PSCommandPath
$__extractedArgs = @($args)
if ($__extractedArgs -contains '-SelfTest') {
    [pscustomobject]@{
        Function = $__extractedFunctionName
        Command = $__extractedCommandName
        Script = $__extractedScriptPath
        Exists = [bool](Test-Path -LiteralPath $__extractedScriptPath)
        Mode = 'SelfTest'
    } | ConvertTo-Json -Compress
    return
}

function Find-BackupDockerSourcePathInWorkspace {
    param([Parameter(Mandatory)][string]$RepoSlug)

    $repoSlugLower = $RepoSlug.ToLowerInvariant()
    $currentPath = (Get-Location).Path

    $searchRoots = New-Object System.Collections.Generic.List[string]
    foreach ($root in @('F:\study', 'F:\backup')) {
        if (Test-Path -LiteralPath $root -PathType Container -and -not $searchRoots.Contains($root)) {
            $searchRoots.Add($root)
        }
    }

    $candidate = $currentPath
    while ($candidate) {
        if (-not $searchRoots.Contains($candidate)) {
            $searchRoots.Add($candidate)
        }

        $parent = Split-Path -Parent $candidate
        if (-not $parent -or $parent -eq $candidate) {
            break
        }

        $candidate = $parent
    }

    foreach ($root in $searchRoots) {
        if (-not (Test-Path -LiteralPath $root -PathType Container)) {
            continue
        }

        $directMatch = Get-ChildItem -LiteralPath $root -Directory -ErrorAction SilentlyContinue |
            Where-Object {
                $leaf = $_.Name.ToLowerInvariant()
                $leaf -eq $repoSlugLower -or (Get-BackupDockerRepoSlug -Path $_.FullName).Equals($RepoSlug, [System.StringComparison]::OrdinalIgnoreCase)
            } |
            Select-Object -First 1

        if ($directMatch) {
            return $directMatch.FullName
        }

        $recursiveMatch = Get-ChildItem -LiteralPath $root -Directory -Recurse -ErrorAction SilentlyContinue |
            Where-Object {
                $leaf = $_.Name.ToLowerInvariant()
                $leaf -eq $repoSlugLower -or (Get-BackupDockerRepoSlug -Path $_.FullName).Equals($RepoSlug, [System.StringComparison]::OrdinalIgnoreCase)
            } |
            Select-Object -First 1

        if ($recursiveMatch) {
            return $recursiveMatch.FullName
        }
    }

    return $null
}

& $__extractedCommandName @__extractedArgs