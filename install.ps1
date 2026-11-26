$ErrorActionPreference = 'Stop'

$repo = if ($env:AGY_CODER_REPO) { $env:AGY_CODER_REPO } else { 'cherryblossomdrop/agy-coder' }
$ref = if ($env:AGY_CODER_REF) { $env:AGY_CODER_REF } else { 'main' }

$geminiRoot = Join-Path $HOME '.gemini'
$pluginsDir = Join-Path $geminiRoot 'config\plugins'
$targetDir = Join-Path $pluginsDir 'agy-coder'
$backupDir = Join-Path $geminiRoot 'backup-pre-plugin'

$localRoot = $null
if ($PSScriptRoot -and (Test-Path (Join-Path $PSScriptRoot 'plugin.json'))) {
    $localRoot = $PSScriptRoot
}

$tempDir = $null
try {
    if ($localRoot) {
        $sourceRoot = $localRoot
        Write-Host "Installing agy-coder from local source: $sourceRoot"
    }
    else {
        $tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy_coder_" + [System.Guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
        $zipPath = Join-Path $tempDir 'agy-coder.zip'
        $zipUrl = "https://github.com/$repo/archive/refs/heads/$ref.zip"
        Write-Host "Downloading agy-coder ($repo@$ref)..."
        Invoke-WebRequest -Uri $zipUrl -OutFile $zipPath -UseBasicParsing
        Expand-Archive -Path $zipPath -DestinationPath $tempDir -Force

        $manifestFile = Get-ChildItem -Path $tempDir -Filter 'plugin.json' -Recurse -File | Select-Object -First 1
        if (-not $manifestFile) {
            throw "Downloaded archive does not contain plugin.json"
        }
        $sourceRoot = $manifestFile.DirectoryName
    }

    # Only migrate conflicting standalone coder.md; never touch GEMINI.md or rules/*.
    if ($env:AGY_KEEP_LOOSE -ne '1') {
        $looseAgentsDir = Join-Path $geminiRoot 'config\agents'
        $looseCoder = Join-Path $looseAgentsDir 'coder.md'
        if (Test-Path $looseCoder -PathType Leaf) {
            $destBackup = Join-Path $backupDir 'config\agents\coder.md'
            $destParent = Split-Path -Path $destBackup -Parent
            New-Item -ItemType Directory -Path $destParent -Force | Out-Null
            Copy-Item -Path $looseCoder -Destination $destBackup -Force
            Remove-Item -Path $looseCoder -Force
            Write-Host "Backed up and removed conflicting standalone agent: config\agents\coder.md -> $destBackup"

            $remaining = Get-ChildItem -Path $looseAgentsDir -Force -ErrorAction SilentlyContinue
            if (-not $remaining -or $remaining.Count -eq 0) {
                Remove-Item -Path $looseAgentsDir -Force
            }
        }
    }

    New-Item -ItemType Directory -Path $pluginsDir -Force | Out-Null
    if (Test-Path $targetDir) {
        Remove-Item -Path $targetDir -Recurse -Force
    }
    New-Item -ItemType Directory -Path $targetDir -Force | Out-Null

    $payloadFiles = @(
        'plugin.json',
        'LICENSE',
        'README.md',
        'README.en.md',
        'install.ps1',
        'install.sh',
        'uninstall.ps1',
        'uninstall.sh'
    )
    foreach ($fileName in $payloadFiles) {
        $srcFile = Join-Path $sourceRoot $fileName
        if (Test-Path $srcFile -PathType Leaf) {
            Copy-Item -Path $srcFile -Destination (Join-Path $targetDir $fileName) -Force
        }
    }

    $payloadDirs = @('assets', 'agents', 'rules', 'skills')
    foreach ($dirName in $payloadDirs) {
        $srcDir = Join-Path $sourceRoot $dirName
        if (Test-Path $srcDir -PathType Container) {
            Copy-Item -Path $srcDir -Destination (Join-Path $targetDir $dirName) -Recurse -Force
        }
    }

    Write-Host "Installed agy-coder to $targetDir"

    $agyCmd = Get-Command agy -ErrorAction SilentlyContinue
    if ($agyCmd) {
        Write-Host "Validating plugin with agy CLI..."
        & agy plugin validate $targetDir --strict
        if ($LASTEXITCODE -ne 0) {
            throw "agy plugin validate failed with exit code $LASTEXITCODE"
        }
    }
    else {
        Write-Host "Note: 'agy' CLI not found on PATH; skipped strict CLI validation."
    }

    Write-Host "Done! Restart or open a new Antigravity turn to activate agy-coder."
}
finally {
    if ($tempDir -and (Test-Path $tempDir)) {
        Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
