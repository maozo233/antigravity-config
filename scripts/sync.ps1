param(
    [switch]$InstallPowertools,
    [switch]$SkipPowertools,
    [switch]$WithCodex,
    [switch]$SkipCodex
)

$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
$GeminiDir = Join-Path $HOME ".gemini"
$ConfigDir = Join-Path $GeminiDir "config"
$AgentsDir = Join-Path $ConfigDir "agents"
$SkillsDir = Join-Path $ConfigDir "skills"
$PowertoolsPluginDir = Join-Path $ConfigDir "plugins\agy-powertools"
$PowertoolsDataDir = Join-Path $GeminiDir "antigravity\plugin_data\agy-powertools"

New-Item -ItemType Directory -Force -Path $GeminiDir, $AgentsDir, $SkillsDir, $PowertoolsDataDir | Out-Null

# 1. Sync global rules (GEMINI.md: HANDOFF + AGENTS.md reminder + parallel scheduling + language)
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

# 3. Sync all global skills (recursively, including references/)
Get-ChildItem -Path (Join-Path $RepoRoot "skills") -Directory | ForEach-Object {
    $TargetSkillDir = Join-Path $SkillsDir $_.Name
    New-Item -ItemType Directory -Force -Path $TargetSkillDir | Out-Null
    Copy-Item -Recurse -Force (Join-Path $_.FullName "*") $TargetSkillDir
    Write-Host "[OK] Synced skill -> $TargetSkillDir"
}

# 4. Install/update Agy Powertools automatically if missing (or forced)
$ShouldInstallPowertools = (-not $SkipPowertools) -and ($InstallPowertools -or (-not (Test-Path (Join-Path $PowertoolsPluginDir "plugin.json"))))
if ($ShouldInstallPowertools) {
    $TempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("agy-powertools-" + [guid]::NewGuid().ToString("N"))
    Write-Host "[INFO] Installing Agy Powertools from GitHub into $TempDir ..."
    try {
        git clone --depth 1 https://github.com/WhiteBr1ck/agy-powertools.git $TempDir
        Push-Location $TempDir
        powershell -NoProfile -ExecutionPolicy Bypass -File ./install.ps1
        Pop-Location
        Write-Host "[OK] Agy Powertools installed."
    } finally {
        if (Test-Path $TempDir) {
            Remove-Item -Recurse -Force $TempDir -ErrorAction SilentlyContinue
        }
    }
} else {
    Write-Host "[INFO] Agy Powertools already installed (or skipped)."
}

# 5. Sync Agy Powertools settings & custom.css
$PowertoolsSrcDir = Join-Path $RepoRoot "powertools"
foreach ($file in @("settings.json", "custom.css")) {
    $src = Join-Path $PowertoolsSrcDir $file
    if (Test-Path $src) {
        Copy-Item -Force $src (Join-Path $PowertoolsDataDir $file)
        Write-Host "[OK] Synced Powertools config -> $PowertoolsDataDir\$file"
    }
}

# 6. Optional: mount ChatGPT Plus (Codex) subagent plugin on demand
$CodexSrcDir = Join-Path $RepoRoot "plugins\codex-plus-bridge"
$CodexDstDir = Join-Path $ConfigDir "plugins\codex-plus-bridge"
if ((Test-Path $CodexSrcDir) -and (-not $SkipCodex)) {
    $MountCodex = $false
    if ($WithCodex -or (Test-Path (Join-Path $CodexDstDir "plugin.json"))) {
        $MountCodex = $true
    } elseif ([Environment]::UserInteractive -and (-not [Console]::IsInputRedirected)) {
        $Reply = Read-Host "Mount optional ChatGPT Plus (Codex) subagent plugin? [y/N]"
        if ($Reply -match '^(y|yes)$') {
            $MountCodex = $true
        }
    }

    if ($MountCodex) {
        New-Item -ItemType Directory -Force -Path $CodexDstDir | Out-Null
        Copy-Item -Recurse -Force (Join-Path $CodexSrcDir "*") $CodexDstDir
        Write-Host "[OK] Synced optional plugin -> $CodexDstDir (ships disabled by default; enable in Antigravity Customizations after running 'npm install -g @openai/codex && codex login')"
    } else {
        Write-Host "[INFO] Skipped optional codex-plus-bridge plugin (pass -WithCodex to mount)."
    }
}

Write-Host "`nDone. Open a new Antigravity conversation (and restart Antigravity if Powertools was freshly installed)."
