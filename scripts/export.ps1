$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$GeminiDir = Join-Path $HOME ".gemini"
$ConfigDir = Join-Path $GeminiDir "config"
$AgentsDir = Join-Path $ConfigDir "agents"
$SkillsDir = Join-Path $ConfigDir "skills"
$PowertoolsDataDir = Join-Path $GeminiDir "antigravity\plugin_data\agy-powertools"
$CodexDir = Join-Path $ConfigDir "plugins\codex-cli-bridge"

# 1. Export GEMINI.md
if (Test-Path (Join-Path $GeminiDir "GEMINI.md")) {
    Copy-Item -Force (Join-Path $GeminiDir "GEMINI.md") (Join-Path $RepoRoot "GEMINI.md")
    Write-Host "[EXPORT] GEMINI.md"
}

# 2. Export managed global subagents
Get-ChildItem -Path (Join-Path $RepoRoot "agents") -Filter "*.md" | ForEach-Object {
    $src = Join-Path $AgentsDir $_.Name
    if (Test-Path $src) {
        Copy-Item -Force $src $_.FullName
        Write-Host "[EXPORT] agents/$($_.Name)"
    }
}

# 3. Export managed global skills
Get-ChildItem -Path (Join-Path $RepoRoot "skills") -Directory | ForEach-Object {
    $srcDir = Join-Path $SkillsDir $_.Name
    if (Test-Path $srcDir) {
        Copy-Item -Recurse -Force (Join-Path $srcDir "*") $_.FullName
        Write-Host "[EXPORT] skills/$($_.Name)"
    }
}

# 4. Export sanitized Agy Powertools config only (never caches/logs/credentials)
foreach ($file in @("settings.json", "custom.css")) {
    $src = Join-Path $PowertoolsDataDir $file
    if (Test-Path $src) {
        Copy-Item -Force $src (Join-Path $RepoRoot "powertools\$file")
        Write-Host "[EXPORT] powertools/$file"
    }
}

# 5. Export codex-cli-bridge plugin files if installed locally
if (Test-Path (Join-Path $CodexDir "plugin.json")) {
    $dstCodex = Join-Path $RepoRoot "plugins\codex-cli-bridge"
    New-Item -ItemType Directory -Force -Path $dstCodex | Out-Null
    Copy-Item -Recurse -Force (Join-Path $CodexDir "*") $dstCodex
    Write-Host "[EXPORT] plugins/codex-cli-bridge"
}

Write-Host "`nExport complete. Run 'git status' and 'git diff' in $RepoRoot to review before committing."
