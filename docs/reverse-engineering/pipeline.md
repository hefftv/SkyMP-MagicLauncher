# Reverse-engineering pipeline

**Purpose:** From user-owned launcher packages, extract a deployable **ServerProfile** + file manifest for MagicLauncher.

**Scope:** Interoperability / profile extraction. Static analysis first. No DRM/AC bypass, no credential reuse, no redistributing game assets.

**Home:** `tools/re-pipeline/` (to be implemented). Samples under `samples/` (**gitignored**).

## Folder layout per sample

```text
samples/quarantine/<sample-id>/
  original/           # untouched bytes + SHA-256
  meta/intake.json
  meta/triage.md
  extracted/
  inventory/files.csv
  inventory/artifacts.json
  profiles/<server-id>/
    ServerProfile.json
    profile.yaml
    file-manifest.csv
    launch-recipe.md
    unknowns.md
  observation/        # optional
```

Sample id: `YYYYMMDD-<shortname>-<sha256-12>`

## Stages

| # | Stage | Tools | Output |
|---|-------|-------|--------|
| 0 | Intake | `Get-FileHash` | `intake.json` |
| 1 | Triage | 7z, strings | ZIP/NSIS/Inno/MSI/Electron/MO2/custom |
| 2 | Extract | 7z, innounp, lessmsi, asar | `extracted/root` |
| 3 | Inventory | hash walk, parsers | `files.csv`, `artifacts.json` |
| 4 | Normalize | JSON schema | draft ServerProfile |
| 5 | Diff | two inventories | shared vs unique |
| 6 | Emit | templates | recipe + unknowns + acceptance |
| 7 | Optional observe | ProcMon, before/after snapshots | fill gaps only |

**Rule:** If `Data/` + settings + plugins.txt appear after extract, **stop** — do not decompile protected EXEs.

## High-value artifacts

- `plugins.txt`, `loadorder.txt`, `modlist.txt`
- `skymp5-client-settings.txt`, `skymp_config.json`
- `Data/Platform/**`, `Data/SKSE/Plugins/**`
- `manifest.json`, `mods.json`, `version.json`, Electron `app-update.yml`
- Updater base URLs (document only)

**Redact:** tokens, cookies, passwords.

## Automation sketch

```text
tools/re-pipeline/
  Run-Pipeline.ps1
  stages/00-intake.ps1 … 06-emit.ps1
  lib/*.ps1
  schemas/ → ../../schemas/server-profile.schema.json
  templates/
```

## Acceptance (“good-enough”)

1. File manifest complete for Data/SKSE needs  
2. Load order reproduces without missing masters  
3. SKSE loader + required DLLs identified  
4. Settings keys captured or marked N/A  
5. Launch recipe documented  
6. Connection host/port without stolen creds  
7. Version pins recorded  
8. No `blocker` unknowns  
9. Manual smoke test reaches expected join state  

## Ethics checklist

- Own/licensed package only  
- No asset redistribution  
- No DRM/AC bypass  
- No credential harvesting  
- Respect server ToS for alternate clients  
- Keep samples private  

## Decision tree

```
Have Data/ + plugins or settings?
  YES → inventory → ServerProfile
  NO → Electron asar? → extract configs
  NO → NSIS/Inno/MSI? → extract
  NO → strings + optional VM snapshot
  still blocked → unknowns.md; ask user for modpack export
```
