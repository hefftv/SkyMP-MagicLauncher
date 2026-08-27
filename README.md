# SkyMP MagicLauncher

One Windows launcher install → many Skyrim RP (SkyMP) server profiles, without reinstalling Skyrim or stomping Steam `Data/`.

## Status

**Planning + docs + installer stub.** Native C++ app scaffold is next (see [docs/TODO.md](docs/TODO.md)).

## Docs

Start at **[docs/README.md](docs/README.md)** — plan, research, feature designs, RE pipeline, C++ vs C#, Windows installer.

| Key docs | |
|----------|--|
| [docs/PLAN.md](docs/PLAN.md) | Master plan |
| [docs/TODO.md](docs/TODO.md) | Phased tasks |
| [docs/features/](docs/features/) | Discord, Nexus, mod store, sequencer, load order, diffs, bugs |
| [LEGAL.md](LEGAL.md) | Disclaimer |
| [CONTRIBUTING.md](CONTRIBUTING.md) | How to contribute |
| [CHANGELOG.md](CHANGELOG.md) | Release notes |
| [docs/build/tech-stack.md](docs/build/tech-stack.md) | **C++ preferred** (SkyMP-aligned) |
| [docs/build/windows-installer.md](docs/build/windows-installer.md) | Inno Setup |

## Architecture (short)

- **GameRoot** — Steam Skyrim (read-only)
- **RuntimeRoot** — managed play tree (junctions/hardlinks)
- **ContentStore** — deduped mods
- **Profile** — per-server settings + load order ([schema](schemas/server-profile.schema.json))

There is no desktop launcher in [skymp-C](https://github.com/hefftv/skymp-C); this project orchestrates SKSE + SkyrimPlatform + `skymp5-client` per profile.

## Windows installer

Inno Setup script: [`installer/MagicLauncher.iss`](installer/MagicLauncher.iss)

```bat
:: after CMake Release build staged into installer\payload\
ISCC installer\MagicLauncher.iss
```

Output: `dist\SkyMP-MagicLauncher-Setup-0.1.0.exe` (non-admin `{localappdata}` install).

## Samples

Place owned launcher ZIPs/EXEs under `samples/` (gitignored). Follow [docs/reverse-engineering/intake-checklist.md](docs/reverse-engineering/intake-checklist.md).

## License

TBD — project code intended MIT; do not redistribute extracted third-party mod assets.
