# TODO — SkyMP MagicLauncher

Status legend: `[ ]` todo · `[~]` in progress · `[x]` done · `[-]` cancelled

## Phase 0 — Scaffold (now)

- [x] Document master plan (`docs/PLAN.md`)
- [x] Document research findings under `docs/`
- [x] ServerProfile JSON schema stub (`schemas/server-profile.schema.json`)
- [x] Inno Setup script stub (`installer/MagicLauncher.iss`)
- [x] Root `.gitignore` (exclude `samples/`, build trees)
- [x] CMake project skeleton (`CMakeLists.txt`, `src/app`, `src/core`, presets)
- [x] Tech-stack decision documented: **C++20 primary** (`docs/build/tech-stack.md`)
- [ ] vcpkg manifest (`vcpkg.json`) — nlohmann_json, spdlog, (optional imgui)
- [ ] CI workflow: Windows MSVC build + Inno artifact upload
- [ ] Wire Inno to staged `installer/payload`; produce unsigned Setup.exe
- [ ] Decide MVP UI: Dear ImGui vs WinUI vs C# shell (spike ≤2 days) — default lean ImGui

## Phase 1 — MVP (one profile)

- [ ] GameRoot detection (Steam library walk + manual browse)
- [ ] Edition fingerprint (SE vs AE / exe version)
- [ ] RuntimeRoot create + junction/hardlink planner
- [ ] Write `Data/Platform/Plugins/skymp5-client-settings.txt`
- [ ] Write `%LOCALAPPDATA%\Skyrim Special Edition\Plugins.txt` (or RuntimeRoot-local equivalent)
- [ ] Launch `skse64_loader.exe` with correct cwd
- [ ] Process monitor + basic log viewer
- [ ] Prove: Steam GameRoot unmodified after launch

## Phase 2 — Multi-server

- [ ] Profile CRUD under LauncherHome
- [ ] Transactional activate/deactivate with rollback journal
- [ ] Global single-instance mutex
- [ ] Per-profile saves redirect
- [ ] Edition gate (refuse SE profile on AE root)

## Phase 3 — ContentStore

- [ ] CAS blob store (`sha256` layout)
- [ ] Package manifests + integrity verify
- [ ] Hardlink materialization from store → RuntimeRoot
- [ ] GC / refcount unused blobs
- [ ] Degraded copy-on-activate fallback

## Phase 4 — RE pipeline + import

- [ ] `tools/re-pipeline/stages/00-intake.ps1`
- [ ] `01-triage.ps1` / `02-extract.ps1` / `03-inventory.ps1`
- [ ] `04-normalize.ps1` → ServerProfile draft
- [ ] `06-emit.ps1` → launch-recipe + unknowns
- [ ] Import CLI: `magiclauncher import <profile.json> <content-root>`
- [ ] Quarantine UI/CLI review before materializing store

## Phase 5 — Updates (later)

- [ ] Per-profile updater adapter interface
- [ ] HTTP manifest + hash verify (patterns from Heavy-RP / FRACTAL)
- [ ] Repair / delta apply
- [ ] Document: never scrape pirated packs; user-owned URLs only

## Phase 6 — Release polish

- [ ] Code signing certificate + Inno `SignTool`
- [ ] SmartScreen / AV exclusion docs for users
- [ ] Crash dump / log bundle export
- [ ] Optional `.skympprofile.json` file association
- [ ] README quickstart for players and contributors

## Research follow-ups (when samples arrive)

- [x] Fold client-install inventory into `docs/research/client-contract.md` (PluginsNoLoad, CRC manifest, SP pins)
- [x] Extend ServerProfile schema (`publicKeys`, `mods` CRC, `statePaths`, `artifacts`)
- [ ] Intake first owned launcher ZIP/EXE under `samples/` (gitignored)
- [ ] Produce first `good-enough` ServerProfile
- [ ] Diff two server packs → shared vs unique content map
- [ ] Note any `skymp_config.json` / `server-info-ignore` quirks
- [ ] Confirm required `SkyrimSE.exe` builds per pack (e.g. 1.6.1170)
- [ ] Per-profile isolate `PluginsNoLoad` in overlay activate (Phase 1/2)

## Open questions

- [ ] Prefer full clone RuntimeRoot vs junction-to-GameRoot for vanilla masters? (spike)
- [ ] Does launching outside Steam break overlay / DRM expectations for user’s installs?
- [ ] Per-server ToS: are alternate clients allowed?
- [ ] ImGui sufficient for v1 UX, or need WPF/WinUI for trust?

## Explicitly out of scope (do not TODO)

- DRM / anti-cheat bypass
- Redistributing extracted ESPs/BSAs from server packs
- Credential / token harvesting from third-party launchers
- Full MO2 USVFS reimplementation in v1
