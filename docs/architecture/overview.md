# Architecture overview

## Concepts

### GameRoot

Detected Skyrim Special Edition or Anniversary Edition install (Steam AppID **489830**, or manual path).

Contains:

- `SkyrimSE.exe`
- Vanilla `Data/*.esm` + BSAs
- Engine dependencies (bink, etc.)

**Policy:** MagicLauncher treats GameRoot as **read-only**. Community launchers that clone Skyrim validate this approach ([FRACTAL](https://github.com/FRACTAL-GAME-STUDIOS/skymp-launcher), Heavy-RP).

### RuntimeRoot

Managed working directory under LauncherHome (or a user-chosen SSD path) where the game actually runs.

Built by combining:

1. Engine + vanilla content from GameRoot (junctions/hardlinks/copies)
2. Profile overlay from ContentStore
3. Mutable overrides (`skymp5-client-settings.txt`, local INIs)

Launch working directory = RuntimeRoot. Executable = `skse64_loader.exe`.

### ContentStore

Content-addressed storage:

```
%LocalAppData%\SkyMP-MagicLauncher\store\
  blobs\ab\cd\<sha256>
  packages\<packageId>\manifest.json
```

Same file used by two servers → one blob. Profiles reference packages + relative path maps.

### Profile

One RP server’s playable configuration. Canonical on-disk form: `profiles\<id>\profile.json` conforming to [ServerProfile](server-profile.md).

Includes:

- Display name, edition (SE|AE)
- Connection (`server-ip`, `server-port`, `master`, `server-master-key`, flags)
- Runtime pins (SKSE, SkyrimPlatform, skymp5-client, game build hint)
- Load order / Plugins.txt
- Content package refs
- Provenance (import sample hash)

### LauncherHome

```
%LocalAppData%\SkyMP-MagicLauncher\
  config.json
  gameroots.json
  store\
  profiles\<profileId>\
  runtimes\<edition>\
  locks\
  logs\
```

## Data flow

```mermaid
flowchart TB
  GR[GameRoot Steam]
  CS[ContentStore]
  P[Profile]
  RR[RuntimeRoot]
  SKSE[skse64_loader.exe]
  GR --> RR
  CS --> RR
  P --> RR
  RR --> SKSE
```

## Launch state machine

`Idle → Resolving → Activating → Configuring → Launching → Monitoring → (Idle | Error)`

Failures during Activating must **rollback** overlay changes via journal.

## Settings / state the launcher writes or swaps

| Path (relative to RuntimeRoot unless noted) | Purpose |
|---------------------------------------------|---------|
| `Data/Platform/Plugins/skymp5-client-settings.txt` | SkyMP connection JSON |
| `Data/Platform/PluginsNoLoad/` | Auth sessions — **must be per-profile** |
| `%LOCALAPPDATA%\Skyrim Special Edition\Plugins.txt` | Load order (`*Plugin.esp`) — may need RuntimeRoot-aware strategy if using cloned tree |
| Profile `overrides/` | Mutable copies that win over store |

See [../research/client-contract.md](../research/client-contract.md).

## What the launcher does *not* do at runtime

- Implement SkyMP networking (that’s `skymp5-client` + SkyrimPlatform)
- Replace Discord/Master API auth UI inside the game (unless a later feature)
- Patch or inject into `SkyrimSE.exe` beyond starting SKSE
