# Intake checklist (when dropping launcher ZIPs/EXEs)

Use for each sample under `samples/` (gitignored).

## Packaging identity

- [ ] Type: NSIS / Inno / Electron-builder / Tauri / MSI / plain ZIP / SFX / folder?
- [ ] Signed? SmartScreen warnings?
- [ ] Ships full game clone, overlay only, or both?

## Paths & detection

- [ ] Steam library walk vs registry vs manual path?
- [ ] GOG / Game Pass / Epic mentioned?
- [ ] Required `SkyrimSE.exe` version string?

## Install layout

- [ ] Living game root separate from Steam?
- [ ] `skse64_loader.exe` present?
- [ ] `Data/Platform/Plugins`, `Data/SKSE/Plugins`?
- [ ] Bundled 7za / `config.json` / `servers.json`?

## Connection contract

- [ ] Fields in `skymp5-client-settings.txt`?
- [ ] Public gateway vs `server-info-ignore` + direct IP?
- [ ] Second file (`skymp_config.json`)?
- [ ] Hard-coded IP vs server list vs master API?

## Mods / parity

- [ ] Manifest format (`mods.json`, etc.)?
- [ ] Hash algorithm? Fail-closed?
- [ ] Rewrites `plugins.txt`? MO2 profile?
- [ ] One Data tree vs multiple profile dirs?

## Launch

- [ ] Exact exe (`skse64_loader.exe` / `SkyrimSE.exe` / custom)?
- [ ] Working directory? Env vars?
- [ ] Kills existing Skyrim processes?

## Updates / identity

- [ ] Update channel (GitHub, VPS, Discord CDN)?
- [ ] Auth: Discord, Master API, offline profileId?
- [ ] Local stamps / `auth.json` to isolate per profile?

## Hopping hazards

- [ ] Disk cost if full clones
- [ ] Can overlays share one base RuntimeRoot?
- [ ] SKSE / Address Library / SP pins
- [ ] Save path behavior
- [ ] Read-only files blocking settings writes

## Analyst notes

```
Sample id:
SHA-256:
Server name:
Edition SE/AE:
Acceptance: draft | good-enough | blocked
Blockers:
```
