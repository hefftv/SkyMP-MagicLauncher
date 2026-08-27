# Research: SkyMP official getting started (links)

Primary narrative: [DeepWiki — Getting Started](https://deepwiki.com/skyrim-multiplayer/skymp/1.1-getting-started)  
Canonical sources: [skyrim-multiplayer/skymp](https://github.com/skyrim-multiplayer/skymp)

## Summary

Official path has **no multi-server desktop launcher** in-tree:

1. **Build** with CMake/VS2022 (Windows) or clang (`build.sh` on Linux server)
2. **Server:** `build/dist/server` → `node dist_back/skymp5-server.js` + `server-settings.json`
3. **Client:** copy `build/dist/client` into Skyrim SE; install SKSE; configure `skymp5-client-settings.txt`; launch via SKSE/SkyrimPlatform

DeepWiki indexes the same CONTRIBUTING / CMake entities (Node 22, Yarn, CMake 3.19+, VS 2022, ~22 GB disk).

## Hyperlink index by topic

### Build

| Doc | URL |
|-----|-----|
| DeepWiki Getting Started | https://deepwiki.com/skyrim-multiplayer/skymp/1.1-getting-started |
| CONTRIBUTING | https://github.com/skyrim-multiplayer/skymp/blob/main/CONTRIBUTING.md |
| Root CMakeLists | https://github.com/skyrim-multiplayer/skymp/blob/main/CMakeLists.txt |
| `build.sh` (Linux) | https://github.com/skyrim-multiplayer/skymp/blob/main/build.sh |
| Dockerfile | https://github.com/skyrim-multiplayer/skymp/blob/main/Dockerfile |

### Client install & settings

| Doc | URL |
|-----|-----|
| Client installation | https://github.com/skyrim-multiplayer/skymp/blob/main/docs/docs_client_installation.md |
| generate_client_settings.cmake | https://github.com/skyrim-multiplayer/skymp/blob/main/cmake/scripts/generate_client_settings.cmake |
| skymp5-client CMakeLists | https://github.com/skyrim-multiplayer/skymp/blob/main/skymp5-client/CMakeLists.txt |
| settingsService.ts | https://github.com/skyrim-multiplayer/skymp/blob/main/skymp5-client/src/services/services/settingsService.ts |
| DistContentsExpected.json | https://github.com/skyrim-multiplayer/skymp/blob/main/unit/DistContentsExpected.json |
| SKSE | https://skse.silverlock.org/ |

### Skyrim Platform

| Doc | URL |
|-----|-----|
| Platform overview | https://github.com/skyrim-multiplayer/skymp/blob/main/docs/docs_skyrim_platform.md |
| Browser / CEF | https://github.com/skyrim-multiplayer/skymp/blob/main/docs/skyrim_platform/browser.md |
| DeepWiki JS plugin system | https://deepwiki.com/skyrim-multiplayer/skymp/3.1.1-javascript-api-and-plugin-system |

### Server / deploy

| Doc | URL |
|-----|-----|
| generate_server_settings.cmake | https://github.com/skyrim-multiplayer/skymp/blob/main/cmake/scripts/generate_server_settings.cmake |
| Deploy docs | https://github.com/skyrim-multiplayer/skymp/blob/main/docs/docs_deploy.md |
| Server config reference | https://github.com/skyrim-multiplayer/skymp/blob/main/docs/docs_server_configuration_reference.md |

## What MagicLauncher must assume

- Client = **files under Skyrim root** + SKSE, not a separate game EXE
- Connection = **settings file** (+ optional PluginsNoLoad auth), not CLI
- `master` default gateway vs offline empty master + `profileId`
- Load-order / CRC verification may be enforced in-game against master manifest
- SE vs AE Address Library mutual exclusion
- **hefftv/skymp-C** matches upstream for client install docs + `generate_client_settings.cmake` / skymp5-client CMake (spot-checked)

## Doc drift / contradictions

| Topic | Note |
|-------|------|
| DeepWiki vs CONTRIBUTING | DeepWiki cites Node **22** / Clang **20**; CONTRIBUTING historically Node 17 / Clang 15 — trust CONTRIBUTING + Dockerfile for builds |
| `docs_running_a_server.md` | May say Windows-only while CONTRIBUTING documents Linux server builds |
| Official “copy into Steam” | Community launchers (Frostfall, Alduinak) isolate — MagicLauncher follows isolation, not Steam stomping |

## Vs community launchers

| Official docs | Community (Frostfall / Alduinak / others) |
|---------------|-------------------------------------------|
| Copy `dist/client` into Skyrim | Clone/isolate game + MO2/Vortex overlays |
| Manual SKSE | Launcher provisions SKSE/client packs |
| No Directory/Nexus story | Directory tickets, Nexus Collections, Client Packs |
| Closed skymp.net installer separate | Open Electron/NSIS/C# launchers |

MagicLauncher bridges the gap: **official client contract** + **community isolation patterns**, implemented in C++.
