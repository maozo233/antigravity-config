param(
    [switch]$InstallPowertools
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$GeminiDir = Join-Path $HOME ".gemini"
$ConfigDir = Join-Path $GeminiDir "config"
$AgentsDir = Join-Path $ConfigDir "agents"
$SaveSkillDir = Join-Path $ConfigDir "skills\save"

New-Item -ItemType Directory -Force -Path $GeminiDir, $AgentsDir, $SaveSkillDir | Out-Null

# 1. Sync global rules (GEMINI.md)
Copy-Item -Force (Join-Path $RepoRoot "GEMINI.md") (Join-Path $GeminiDir "GEMINI.md")
Write-Host "[OK] Synced GEMINI.md -> $GeminiDir\GEMINI.md"

# 2. Sync global subagents & remove deprecated agent files
$LegacyAgents = @("pro-planner.md", "claude-auditor.md", "high-auditor.md")
foreach ($legacy in $LegacyAgents) {
    $legacyPath = Join-Path $AgentsDir $legacy
    if (Test-Path $legacyPath) {
        Remove-Item -Force $legacyPath
        Write-Host "[CLEAN] Removed legacy agent: $legacy"
    }
}

Get-ChildItem -Path (Join-Path $RepoRoot "agents") -Filter "*.md" | ForEach-Object {
    Copy-Item -Force $_.FullName (Join-Path $AgentsDir $_.Name)
    Write-Host "[OK] Synced agent -> $AgentsDir\$($_.Name)"
}

# 3. Sync /save skill
Copy-Item -Force (Join-Path $RepoRoot "skills\save\SKILL.md") (Join-Path $SaveSkillDir "SKILL.md")
Write-Host "[OK] Synced skill -> $SaveSkillDir\SKILL.md"

# 4. Optionally install/update Agy Powertools
if ($InstallPowertools) {
    $TempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-powertools-" + [guid]::NewGuid().ToString("N"))
    Write-Host "[INFO] Cloning Agy Powertools into $TempDir ..."
    try {
        git clone --depth 1 https://github.com/WhiteBr1ck/agy-powertools.git $TempDir
        Push-Location $TempDir
        powershell -NoProfile -ExecutionPolicy Bypass -File ./install.ps1
        Pop-Location
        Write-Host "[OK] Agy Powertools installed. Restart Antigravity if UI entry is not visible yet."
    } finally {
        if (Test-Path $TempDir) {
            Remove-Item -Recurse -Force $TempDir -ErrorAction SilentlyContinue
        }
    }
}

Write-Host "`nDone. Open a new Antigravity conversation for updated rules and subagents to take effect."
