$ErrorActionPreference = 'Stop'

$geminiRoot = Join-Path $HOME '.gemini'
$targetDir = Join-Path $geminiRoot 'config\plugins\agy-coder'
$backupCoder = Join-Path $geminiRoot 'backup-pre-plugin\config\agents\coder.md'

if (Test-Path $targetDir) {
    Remove-Item -Path $targetDir -Recurse -Force
    Write-Host "Removed agy-coder plugin from $targetDir"
}
else {
    Write-Host "agy-coder plugin is not installed at $targetDir"
}

if (Test-Path $backupCoder) {
    Write-Host "Note: previous standalone coder.md backup is preserved at $backupCoder"
}
