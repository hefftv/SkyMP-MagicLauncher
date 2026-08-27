# scripts/publish-wiki.ps1
# Requires: wiki enabled on the repo + git auth that can push to *.wiki.git
# Enable: GitHub UI → Settings → Features → Wikis
#   or:   gh auth login; gh api -X PATCH repos/hefftv/SkyMP-MagicLauncher -f has_wiki=true

param(
  [string]$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path,
  [string]$WikiUrl = "https://github.com/hefftv/SkyMP-MagicLauncher.wiki.git"
)

$ErrorActionPreference = "Stop"
$wiki = Join-Path $env:TEMP "SkyMP-MagicLauncher.wiki"
if (Test-Path $wiki) { Remove-Item -Recurse -Force $wiki }

Write-Host "Cloning $WikiUrl ..."
git clone $WikiUrl $wiki

$map = @{
  "docs/PLAN.md" = "Home.md"
  "docs/TODO.md" = "TODO.md"
  "docs/architecture/overview.md" = "Architecture-Overview.md"
  "docs/architecture/isolation.md" = "Architecture-Isolation.md"
  "docs/architecture/server-profile.md" = "ServerProfile.md"
  "docs/architecture/modules.md" = "Architecture-Modules.md"
  "docs/research/client-contract.md" = "Client-Contract.md"
  "docs/research/external-links.md" = "External-Links.md"
  "docs/research/frostfall-skymp-launcher.md" = "Frostfall-Launcher.md"
  "docs/research/alduinak-launcher.md" = "Alduinak-Launcher.md"
  "docs/research/skymp-getting-started-links.md" = "SkyMP-Getting-Started.md"
  "docs/research/community-launchers.md" = "Community-Launchers.md"
  "docs/research/skymp-c-monorepo.md" = "SkyMP-C-Monorepo.md"
  "docs/reverse-engineering/pipeline.md" = "RE-Pipeline.md"
  "docs/reverse-engineering/intake-checklist.md" = "RE-Intake-Checklist.md"
  "docs/build/tech-stack.md" = "Tech-Stack.md"
  "docs/build/windows-installer.md" = "Windows-Installer.md"
  "docs/build/repo-layout.md" = "Repo-Layout.md"
  "docs/build/wiki-publish.md" = "Wiki-Publish.md"
}

foreach ($src in $map.Keys) {
  $from = Join-Path $RepoRoot $src
  $to = Join-Path $wiki $map[$src]
  if (-not (Test-Path $from)) { throw "Missing $from" }
  Copy-Item $from $to -Force
}

$sidebar = @"
**MagicLauncher**
* [[Home]]
* [[TODO]]
* [[External-Links]]
* [[Wiki-Publish]]

**Architecture**
* [[Architecture-Overview]]
* [[Architecture-Isolation]]
* [[ServerProfile]]
* [[Architecture-Modules]]

**Research**
* [[Client-Contract]]
* [[Frostfall-Launcher]]
* [[Alduinak-Launcher]]
* [[SkyMP-Getting-Started]]
* [[Community-Launchers]]
* [[SkyMP-C-Monorepo]]

**RE / Build**
* [[RE-Pipeline]]
* [[RE-Intake-Checklist]]
* [[Tech-Stack]]
* [[Windows-Installer]]
* [[Repo-Layout]]
"@
Set-Content -Path (Join-Path $wiki "_Sidebar.md") -Value $sidebar -Encoding utf8

Push-Location $wiki
git add -A
git status
git commit -m "docs: publish MagicLauncher knowledge base to wiki"
# GitHub wikis historically use master
git push -u origin HEAD:master
Pop-Location
Write-Host "Done. Browse https://github.com/hefftv/SkyMP-MagicLauncher/wiki"
