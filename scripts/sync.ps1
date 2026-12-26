param(
    [switch]$InstallPowertools,
    [switch]$SkipPowertools,
    [switch]$SyncPowertoolsConfig,
    [switch]$InstallCodegraph,
    [switch]$SkipCodegraph,
    [switch]$UpdateKeleUpstream,
    [switch]$SkipKeleUpstream,
    [switch]$WithGithubReadme,
    [switch]$WithCodex,
    [switch]$SkipCodex,
    [ValidateSet("none", "plus", "pro")]
    [string]$CodexProfile = "pro"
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

# 2. Sync global subagents (fast-runner, gemini-fallback) & remove deprecated ones
$LegacyAgents = @(
    "pro-planner.md",
    "claude-auditor.md",
    "high-auditor.md",
    "core-architect.md",
    "code-auditor.md"
)
foreach ($legacy in $LegacyAgents) {
    $legacyPath = Join-Path $AgentsDir $legacy
    if (Test-Path $legacyPath) {
        Remove-Item -Force $legacyPath
        Write-Host "[CLEAN] Removed legacy agent: $legacy"
    }
}

$RepoAgentsDir = Join-Path $RepoRoot "agents"
if (Test-Path $RepoAgentsDir) {
    Get-ChildItem -Path $RepoAgentsDir -Filter "*.md" | ForEach-Object {
        Copy-Item -Force $_.FullName (Join-Path $AgentsDir $_.Name)
        Write-Host "[OK] Synced agent -> $AgentsDir\$($_.Name)"
    }
}

# 3. Sync global skills (github-readme is opt-in via -WithGithubReadme)
Get-ChildItem -Path (Join-Path $RepoRoot "skills") -Directory | ForEach-Object {
    if ($_.Name -eq "github-readme" -and (-not $WithGithubReadme)) {
        Write-Host "[INFO] Skipped optional skill: github-readme (pass -WithGithubReadme to install/update)"
        return
    }
    $TargetSkillDir = Join-Path $SkillsDir $_.Name
    New-Item -ItemType Directory -Force -Path $TargetSkillDir | Out-Null
    Copy-Item -Recurse -Force (Join-Path $_.FullName "*") $TargetSkillDir
    Write-Host "[OK] Synced skill -> $TargetSkillDir"
}

# 3b. Mirror cross-tool skills into ~/.codex/skills if Codex is installed
$CodexHomeDir = Join-Path $HOME ".codex"
if (Test-Path $CodexHomeDir) {
    $CodexSkillsDir = Join-Path $CodexHomeDir "skills"
    New-Item -ItemType Directory -Force -Path $CodexSkillsDir | Out-Null
    $CodexMirrorSkills = @("save", "load")
    if ($WithGithubReadme) { $CodexMirrorSkills += "github-readme" }
    foreach ($skillName in $CodexMirrorSkills) {
        $srcSkill = Join-Path $RepoRoot "skills\$skillName"
        if (Test-Path $srcSkill) {
            $dstSkill = Join-Path $CodexSkillsDir $skillName
            New-Item -ItemType Directory -Force -Path $dstSkill | Out-Null
            Copy-Item -Recurse -Force (Join-Path $srcSkill "*") $dstSkill
            Write-Host "[OK] Mirrored Codex skill -> $dstSkill"
        }
    }
}

# 3c. Remove deprecated poteto-mode & install/update kele's 7 curated upstream skills (mattpocock + pstack)
foreach ($stalePoteto in @((Join-Path $SkillsDir "poteto-mode"), (Join-Path $HOME ".agents\skills\poteto-mode"))) {
    if (Test-Path $stalePoteto) {
        Remove-Item -Recurse -Force $stalePoteto
        Write-Host "[CLEAN] Removed deprecated skill: $stalePoteto"
    }
}

$KeleUpstreamScript = Join-Path $RepoRoot "skills\kele\scripts\sync_upstream.py"
$KeleUpstreamNames = @(
    "grill-with-docs",
    "improve-codebase-architecture",
    "architect",
    "interrogate",
    "create-verification-skill",
    "maintain-verification-skill",
    "tdd"
)
$KeleUpstreamReady = (Test-Path (Join-Path $SkillsDir "architect\SKILL.md")) -and (Test-Path (Join-Path $SkillsDir "grill-with-docs\SKILL.md"))
if ((Test-Path $KeleUpstreamScript) -and (-not $SkipKeleUpstream) -and ($UpdateKeleUpstream -or (-not $KeleUpstreamReady))) {
    $KeleAction = if ($UpdateKeleUpstream) { "update" } else { "install" }
    Write-Host "[INFO] Running kele upstream skills $KeleAction (mattpocock + pstack) ..."
    $pyCmd = if (Get-Command python3 -ErrorAction SilentlyContinue) { "python3" } else { "python" }
    & $pyCmd $KeleUpstreamScript $KeleAction
    # Mirror into Antigravity's global ~/.gemini/config/skills/ directory
    $AgentsSkillsRoot = Join-Path $HOME ".agents\skills"
    foreach ($upName in $KeleUpstreamNames) {
        $srcUp = Join-Path $AgentsSkillsRoot $upName
        if (Test-Path $srcUp) {
            $dstUp = Join-Path $SkillsDir $upName
            New-Item -ItemType Directory -Force -Path $dstUp | Out-Null
            Copy-Item -Recurse -Force (Join-Path $srcUp "*") $dstUp
            Write-Host "[OK] Synced upstream skill -> $dstUp"
        }
    }
} else {
    Write-Host "[INFO] Kele upstream skills already installed (or skipped; pass -UpdateKeleUpstream to refresh)."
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

# 5. Seed Agy Powertools settings & custom.css on first install only (preserve local edits unless forced)
$PowertoolsSrcDir = Join-Path $RepoRoot "powertools"
foreach ($file in @("settings.json", "custom.css")) {
    $src = Join-Path $PowertoolsSrcDir $file
    $dst = Join-Path $PowertoolsDataDir $file
    if (Test-Path $src) {
        if ($SyncPowertoolsConfig -or (-not (Test-Path $dst))) {
            Copy-Item -Force $src $dst
            Write-Host "[OK] Synced Powertools config -> $dst"
        } else {
            Write-Host "[INFO] Kept existing Powertools config unchanged: $dst (pass -SyncPowertoolsConfig to overwrite)"
        }
    }
}

# 6. Install/wire CodeGraph via tokless if missing (or forced), then re-sync clean GEMINI.md
$McpConfigPath = Join-Path $ConfigDir "mcp_config.json"
$CodegraphWired = (Test-Path $McpConfigPath) -and ((Get-Content -Raw $McpConfigPath) -match '"codegraph"')
$ShouldInstallCodegraph = (-not $SkipCodegraph) -and ($InstallCodegraph -or (-not $CodegraphWired))
if ($ShouldInstallCodegraph) {
    $ToklessExe = Join-Path $env:LOCALAPPDATA "Programs\tokless\tokless.exe"
    if (-not (Test-Path $ToklessExe)) {
        $cmd = Get-Command tokless -ErrorAction SilentlyContinue
        if ($cmd) { $ToklessExe = $cmd.Source }
    }
    if (-not (Test-Path $ToklessExe)) {
        Write-Host "[INFO] Installing tokless CLI ..."
        $prevCI = $env:CI
        try {
            $env:CI = "1"
            Invoke-RestMethod https://raw.githubusercontent.com/HoangP8/tokless/main/scripts/install.ps1 | Invoke-Expression
        } finally {
            if ($null -eq $prevCI) { Remove-Item Env:CI -ErrorAction SilentlyContinue } else { $env:CI = $prevCI }
        }
        $ToklessExe = Join-Path $env:LOCALAPPDATA "Programs\tokless\tokless.exe"
    }
    Write-Host "[INFO] Wiring CodeGraph for Antigravity via tokless ..."
    & $ToklessExe --agents antigravity --tools codegraph --no-autostart --no-project
    # Re-apply repo GEMINI.md to strip any extra default blocks (e.g. Principles) appended by tokless
    Copy-Item -Force (Join-Path $RepoRoot "GEMINI.md") (Join-Path $GeminiDir "GEMINI.md")
    Write-Host "[OK] Wired CodeGraph and restored clean GEMINI.md"
} else {
    Write-Host "[INFO] CodeGraph already wired (or skipped)."
}

# Ensure .codegraph/ is ignored globally by Git
$GlobalIgnore = (git config --global core.excludesfile)
if (-not $GlobalIgnore) {
    $GlobalIgnore = Join-Path $HOME ".gitignore_global"
    git config --global core.excludesfile ($GlobalIgnore -replace '\\', '/')
} else {
    $GlobalIgnore = $GlobalIgnore -replace '^~', $HOME
}
if (-not (Test-Path $GlobalIgnore)) { New-Item -ItemType File -Force -Path $GlobalIgnore | Out-Null }
$IgnoreLines = Get-Content $GlobalIgnore -ErrorAction SilentlyContinue
if ($IgnoreLines -notcontains ".codegraph/") {
    Add-Content -Path $GlobalIgnore -Value ".codegraph/"
    Write-Host "[OK] Added .codegraph/ -> $GlobalIgnore"
}

# 7. Optional: install or update the ChatGPT Pro (Codex) subagent plugin.
#    Always asks (install AND update) unless -WithCodex / -SkipCodex is given.
#    Non-interactive runs without a flag skip it and leave any existing copy untouched.
#    plugin.json ships with "disabled": true, so a fresh install starts disabled; once the
#    user enables it in Antigravity Customizations, that choice wins over the manifest and
#    survives later updates.
$CodexSrcDir = Join-Path $RepoRoot "plugins\codex-cli-bridge"
$CodexDstDir = Join-Path $ConfigDir "plugins\codex-cli-bridge"
$LegacyCodexDir = Join-Path $ConfigDir "plugins\codex-plus-bridge"
if ((Test-Path $CodexSrcDir) -and (-not $SkipCodex)) {
    $CodexInstalled = (Test-Path (Join-Path $CodexDstDir "plugin.json")) -or (Test-Path (Join-Path $LegacyCodexDir "plugin.json"))
    $CodexAction = if ($CodexInstalled) { "Update" } else { "Install" }

    $MountCodex = $false
    if ($WithCodex) {
        $MountCodex = $true
    } elseif ([Environment]::UserInteractive -and (-not [Console]::IsInputRedirected)) {
        $Reply = Read-Host "$CodexAction optional ChatGPT Pro (codex-cli-bridge) plugin? [y/N]"
        if ($Reply -match '^(y|yes)$') {
            $MountCodex = $true
        }
    }

    if ($MountCodex) {
        if (Test-Path $LegacyCodexDir) {
            Remove-Item -Recurse -Force $LegacyCodexDir
            Write-Host "[CLEAN] Removed legacy plugin directory: codex-plus-bridge"
        }
        New-Item -ItemType Directory -Force -Path $CodexDstDir | Out-Null
        Copy-Item -Recurse -Force (Join-Path $CodexSrcDir "*") $CodexDstDir
        $ProfileSrc = Join-Path $CodexSrcDir "profiles\$CodexProfile.md"
        if (Test-Path $ProfileSrc) {
            Copy-Item -Force $ProfileSrc (Join-Path $CodexDstDir "rules\AGENTS.md")
            Write-Host "[OK] Applied Codex profile: $CodexProfile -> $CodexDstDir\rules\AGENTS.md"
        }
        if ($CodexInstalled) {
            Write-Host "[OK] Updated codex-cli-bridge -> $CodexDstDir (existing enabled/disabled state is preserved)"
        } else {
            Write-Host "[OK] Installed codex-cli-bridge -> $CodexDstDir (disabled by default; enable it in Antigravity Customizations)"
        }
    } elseif ($CodexInstalled) {
        Write-Host "[INFO] Kept existing codex-cli-bridge unchanged (pass -WithCodex to update)."
    } else {
        Write-Host "[INFO] Skipped optional codex-cli-bridge plugin (pass -WithCodex to install)."
    }
}

Write-Host "`nDone. Open a new Antigravity conversation (and restart Antigravity if Powertools was freshly installed)."
