# Research: skymp-C monorepo

Source: [hefftv/skymp-C](https://github.com/hefftv/skymp-C) (fork of [skyrim-multiplayer/skymp](https://github.com/skyrim-multiplayer/skymp))

## Verdict

**There is no official desktop launcher** in this monorepo.

Players run multiplayer by installing:

1. Skyrim SE (+ matching SKSE)
2. Built client files from `build/dist/client` copied into the game folder
3. SkyrimPlatform runtime (bundled in client dist / also on Nexus)

The “client” is a **SkyrimPlatform TypeScript plugin** (`skymp5-client`), not a standalone EXE.

## Major folders

| Folder | Role |
|--------|------|
| `skyrim-platform` | C++ SKSE plugin + Chromium/JS runtime for mods |
| `skymp5-client` | TS client plugin → `Data/Platform/Plugins/skymp5-client.js` |
| `skymp5-front` | In-game CEF UI |
| `skymp5-server` | Server |
| `skymp5-functions-lib` / `skymp5-scripts` | Gamemode scripting |
| `client-deps` | AE/SE client dependency packs |
| `cmake` | Build; includes `generate_client_settings.cmake` |
| `docs` | Install, deploy, SP docs |

## Official client install

From `docs/docs_client_installation.md`:

> Once you build this repo, you can see `build/dist/client`. Copy these files into your Skyrim SE folder. SkyMP client requires SKSE.

## Build / settings generation

`skymp5-client/CMakeLists.txt` post-build runs:

```text
cmake -P generate_client_settings.cmake
  -DCLIENT_SETTINGS_JSON_PATH=.../Data/Platform/Plugins/skymp5-client-settings.txt
  -DOFFLINE_MODE=...
```

Default online settings include `master = https://gateway.skymp.net` and `server-ip` / `server-port`.

## Official installer (outside this monorepo)

Upstream CI can trigger a **private** installer repo (`skyrim-multiplayer/skymp5-installer-v2`) via `.github/workflows/trigger-installer.yml` on `main` — not vendored here. Player-facing [skymp.net](https://skymp.net/) install UX is closed-source. MagicLauncher is an independent multi-profile orchestrator, not a fork of that installer.

Canonical dist file list for builds: `unit/DistContentsExpected.json`.

## Implications for MagicLauncher

- MagicLauncher **orchestrates files + process launch**; it does not replace skymp networking.
- Must understand dist layout under `Data/Platform` and `Data/SKSE/Plugins` (see [client-contract.md](client-contract.md)).
- Isolate **PluginsNoLoad** auth state per profile.
- C++/CMake/vcpkg familiarity transfers directly from this monorepo — favoring a **native C++ launcher**.
- TERMS.md: forks must disclose source — MagicLauncher should remain open source if it incorporates GPL-adjacent SP patterns; prefer clean-room orchestration of installed files.
