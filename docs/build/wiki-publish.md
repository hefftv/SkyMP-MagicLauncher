# Wiki publish helper

GitHub Wiki lives at: https://github.com/hefftv/SkyMP-MagicLauncher/wiki

## Enable wiki (once)

Repo → **Settings** → **Features** → check **Wikis**  
Or with authenticated `gh`:

```bash
gh api -X PATCH repos/hefftv/SkyMP-MagicLauncher -f has_wiki=true
```

Creating the first page in the GitHub UI also initializes the wiki git repo.

## Push docs as wiki pages

```powershell
# From repo root, after wiki is enabled:
$wiki = Join-Path $env:TEMP "SkyMP-MagicLauncher.wiki"
if (Test-Path $wiki) { Remove-Item -Recurse -Force $wiki }
git clone https://github.com/hefftv/SkyMP-MagicLauncher.wiki.git $wiki

# Copy selected docs (GitHub wiki uses Home.md + Page-Name.md with dashes)
Copy-Item docs/PLAN.md (Join-Path $wiki "Home.md") -Force
Copy-Item docs/TODO.md (Join-Path $wiki "TODO.md") -Force
Copy-Item docs/architecture/overview.md (Join-Path $wiki "Architecture-Overview.md") -Force
Copy-Item docs/architecture/isolation.md (Join-Path $wiki "Architecture-Isolation.md") -Force
Copy-Item docs/architecture/server-profile.md (Join-Path $wiki "ServerProfile.md") -Force
Copy-Item docs/architecture/modules.md (Join-Path $wiki "Architecture-Modules.md") -Force
Copy-Item docs/research/client-contract.md (Join-Path $wiki "Client-Contract.md") -Force
Copy-Item docs/research/external-links.md (Join-Path $wiki "External-Links.md") -Force
Copy-Item docs/research/frostfall-skymp-launcher.md (Join-Path $wiki "Frostfall-Launcher.md") -Force
Copy-Item docs/research/alduinak-launcher.md (Join-Path $wiki "Alduinak-Launcher.md") -Force
Copy-Item docs/research/skymp-getting-started-links.md (Join-Path $wiki "SkyMP-Getting-Started.md") -Force
Copy-Item docs/research/community-launchers.md (Join-Path $wiki "Community-Launchers.md") -Force
Copy-Item docs/research/skymp-c-monorepo.md (Join-Path $wiki "SkyMP-C-Monorepo.md") -Force
Copy-Item docs/reverse-engineering/pipeline.md (Join-Path $wiki "RE-Pipeline.md") -Force
Copy-Item docs/reverse-engineering/intake-checklist.md (Join-Path $wiki "RE-Intake-Checklist.md") -Force
Copy-Item docs/build/tech-stack.md (Join-Path $wiki "Tech-Stack.md") -Force
Copy-Item docs/build/windows-installer.md (Join-Path $wiki "Windows-Installer.md") -Force
Copy-Item docs/build/repo-layout.md (Join-Path $wiki "Repo-Layout.md") -Force

# Sidebar
@"
**MagicLauncher**
* [[Home]]
* [[TODO]]
* [[External-Links]]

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
"@ | Set-Content (Join-Path $wiki "_Sidebar.md") -Encoding utf8

Push-Location $wiki
git add -A
git status
git commit -m "docs: publish MagicLauncher knowledge base to wiki"
git push origin master
# some wikis use main:
# git push origin HEAD:master
Pop-Location
```

Canonical docs remain in-repo under `docs/`. Wiki is a published mirror for browsing.
