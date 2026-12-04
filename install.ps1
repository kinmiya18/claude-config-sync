# Run this from inside the cloned claude-config-sync folder, on the work PC.
# It merges this repo's config into ~/.claude without touching machine-specific
# secrets (API tokens, machine IDs) that already live there.

$claudeDir = "$env:USERPROFILE\.claude"
$repoDir = $PSScriptRoot

if (-not (Test-Path $claudeDir)) {
    Write-Error "~/.claude not found. Install and run Claude Code at least once first."
    exit 1
}

# 1. Skills (files not on any marketplace - must be copied directly)
Write-Output "Copying skills..."
robocopy "$repoDir\skills" "$claudeDir\skills" /E /R:1 /W:1 /NFL /NDL | Out-Null

# Custom subagents
Write-Output "Copying agents..."
robocopy "$repoDir\agents" "$claudeDir\agents" /E /R:1 /W:1 /NFL /NDL | Out-Null

# 2. Global CLAUDE.md
if (Test-Path "$claudeDir\CLAUDE.md") {
    Write-Warning "$claudeDir\CLAUDE.md already exists - not overwriting. Diff manually: $repoDir\CLAUDE.md"
} else {
    Copy-Item "$repoDir\CLAUDE.md" "$claudeDir\CLAUDE.md"
    Write-Output "Copied CLAUDE.md"
}

# 3. Merge plugin/marketplace config into settings.json, preserving existing keys (tokens etc.)
$settingsPath = "$claudeDir\settings.json"
$snippet = Get-Content "$repoDir\settings.snippet.json" -Raw | ConvertFrom-Json

if (Test-Path $settingsPath) {
    $settings = Get-Content $settingsPath -Raw | ConvertFrom-Json
} else {
    $settings = [PSCustomObject]@{}
}

foreach ($key in @("enabledPlugins", "extraKnownMarketplaces")) {
    if (-not $settings.PSObject.Properties[$key]) {
        $settings | Add-Member -MemberType NoteProperty -Name $key -Value $snippet.$key
    } else {
        foreach ($prop in $snippet.$key.PSObject.Properties) {
            $settings.$key | Add-Member -MemberType NoteProperty -Name $prop.Name -Value $prop.Value -Force
        }
    }
}

$settings | ConvertTo-Json -Depth 10 | Set-Content $settingsPath
Write-Output "Merged plugin/marketplace config into settings.json (existing keys like API tokens left untouched)"

# 4. CodeGraph CLI + wire into Claude Code
Write-Output "Installing CodeGraph..."
npm install -g @colbymchenry/codegraph
codegraph install --target claude --location global --yes

Write-Output ""
Write-Output "Done. Restart Claude Code, then in each project you want indexed: cd <project> && codegraph init"
