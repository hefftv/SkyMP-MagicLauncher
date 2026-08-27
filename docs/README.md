# SkyMP MagicLauncher — Documentation

One launcher install, many Skyrim RP server profiles — without stomping Steam Skyrim or reinstalling the game per server.

| Doc | Purpose |
|-----|---------|
| [PLAN.md](PLAN.md) | Master product & architecture plan |
| [TODO.md](TODO.md) | Tracked work items and phases |
| [architecture/overview.md](architecture/overview.md) | Core concepts: GameRoot, RuntimeRoot, ContentStore, Profile |
| [architecture/isolation.md](architecture/isolation.md) | Why RuntimeRoot + junctions/hardlinks |
| [architecture/server-profile.md](architecture/server-profile.md) | ServerProfile contract (launcher ↔ RE pipeline) |
| [architecture/modules.md](architecture/modules.md) | Code module breakdown (C++ preferred) |
| [research/skymp-c-monorepo.md](research/skymp-c-monorepo.md) | What [skymp-C](https://github.com/hefftv/skymp-C) actually ships |
| [research/client-contract.md](research/client-contract.md) | Files, settings, connect path the launcher must manage |
| [research/community-launchers.md](research/community-launchers.md) | Taxonomy of launchers in the wild |
| [research/external-links.md](research/external-links.md) | **Hyperlink index** (Frostfall, Alduinak, DeepWiki, upstream) |
| [research/frostfall-skymp-launcher.md](research/frostfall-skymp-launcher.md) | [F02K/SkyMP-Launcher](https://github.com/F02K/SkyMP-Launcher) Directory/MO2/Client Pack |
| [research/alduinak-launcher.md](research/alduinak-launcher.md) | [Alduinak skymp5-launcher](https://github.com/MesaIndigoRoleplay/alduinak/tree/main/skymp5-launcher) |
| [research/skymp-getting-started-links.md](research/skymp-getting-started-links.md) | [DeepWiki Getting Started](https://deepwiki.com/skyrim-multiplayer/skymp/1.1-getting-started) |
| [reverse-engineering/pipeline.md](reverse-engineering/pipeline.md) | Defensive analysis pipeline for owned packages |
| [reverse-engineering/intake-checklist.md](reverse-engineering/intake-checklist.md) | Questions when dropping ZIPs/EXEs |
| [build/tech-stack.md](build/tech-stack.md) | C++ vs C# decision (SkyMP-aligned) |
| [build/windows-installer.md](build/windows-installer.md) | Easy Windows installer (Inno Setup) |
| [build/repo-layout.md](build/repo-layout.md) | Intended source tree |
| [build/wiki-publish.md](build/wiki-publish.md) | Publish `docs/` → GitHub Wiki |
| [features/discord-oauth.md](features/discord-oauth.md) | Discord OAuth / play-session planes |
| [features/nexus-integration.md](features/nexus-integration.md) | Nexus API downloads into ContentStore |
| [features/mod-store.md](features/mod-store.md) | Packages + profile modlists |
| [features/mod-sequencer.md](features/mod-sequencer.md) | Apply modlist → RuntimeRoot |
| [features/load-order.md](features/load-order.md) | Server / manual / auto order |
| [features/launcher-diff.md](features/launcher-diff.md) | Sense changes between packs/receipts |
| [features/bug-reporting.md](features/bug-reporting.md) | In-app bug form + redaction |

Repo root also has [LEGAL.md](../LEGAL.md), [CONTRIBUTING.md](../CONTRIBUTING.md), [CHANGELOG.md](../CHANGELOG.md).

## Quick decisions

1. **No official desktop launcher** in the SkyMP monorepo — client is SKSE + SkyrimPlatform + `skymp5-client`.
2. **Isolation:** pristine Steam `GameRoot` + managed `RuntimeRoot` (not shared `Data/`).
3. **Implementation lean:** native **C++20 / CMake / vcpkg** core (matches skymp-C); optional thin UI layer.
4. **Windows packaging:** **Inno Setup** single-file installer from CI artifacts.
5. **Import path:** RE pipeline → `ServerProfile.json` → Import wizard / CLI.
