# Module breakdown (C++ preferred)

Target language: **C++20**. Build: **CMake + MSVC**. Deps: **vcpkg**.

## Libraries / targets

| Target | Responsibility |
|--------|----------------|
| `magiclauncher_core` | Domain models: Profile, Package, Edition, VersionPin, Result types |
| `magiclauncher_gameroot` | Steam library detection, path validation, exe version fingerprint |
| `magiclauncher_store` | ContentStore CAS put/get, manifests, verify, GC |
| `magiclauncher_overlay` | Junction/hardlink planner, transactional activate/deactivate, rollback journal |
| `magiclauncher_runtime` | SKSE / Platform / client pin checks; materialize runtime bits |
| `magiclauncher_settings` | Write `skymp5-client-settings.txt`, Plugins.txt |
| `magiclauncher_launch` | Process spawn/monitor, logs |
| `magiclauncher_import` | Parse ServerProfile JSON; ingest folder → store |
| `magiclauncher_auth` | Discord/Master/Directory/Offline auth providers |
| `magiclauncher_nexus` | Nexus API key + downloads into ContentStore |
| `magiclauncher_sequencer` | Modlist → overlay plan → plugins.txt + LaunchReceipt |
| `magiclauncher_loadorder` | server / manual / auto strategies |
| `magiclauncher_diff` | Inventory/receipt/pack change reports |
| `magiclauncher_support` | Bug report form, redaction, log bundles |
| `magiclauncher_app` | UI + CLI entry (ImGui MVP or Win32) |
| `magiclauncher_native` | Optional: isolated Win32 reparse helpers if needed |

## Suggested source layout

See [../build/repo-layout.md](../build/repo-layout.md).

## Dependencies (planned)

| Library | Use |
|---------|-----|
| `nlohmann_json` | ServerProfile + settings |
| `spdlog` | Logging |
| `imgui` (+ backend) | MVP UI |
| Win32 APIs | Hardlink (`CreateHardLinkW`), junctions, process |

Avoid pulling Chromium/Electron — SkyMP already ships CEF inside the game via SkyrimPlatform; the launcher should stay thin.

## CLI surface (Phase 1+)

```
magiclauncher detect-game
magiclauncher profile list|show|add|remove
magiclauncher activate <profileId>
magiclauncher play <profileId>
magiclauncher import --profile path.json --content path/
magiclauncher verify <profileId>
```

GUI calls the same core APIs.

## Test strategy

- Unit: path normalize, plugins.txt parse, JSON schema fixtures
- Integration: activate/deactivate on a fake RuntimeRoot fixture (no real Skyrim required)
- Manual: one owned server pack smoke test
