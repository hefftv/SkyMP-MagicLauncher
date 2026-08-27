# Contributing to SkyMP MagicLauncher

Thanks for helping. Please read [LEGAL.md](LEGAL.md) before contributing features that touch Discord, Nexus, or third-party launcher analysis.

## Ground rules

- Prefer **interop** with SkyMP’s open client contract; do not bypass DRM, anti-cheat, or Nexus paywalls.
- Do not commit game assets, mod archives, API keys, or OAuth tokens.
- Keep `samples/` local (gitignored).
- Match existing C++20 / CMake / docs style; small focused PRs beat megapatches.

## Getting started

1. Fork and clone the repo.
2. Install Visual Studio 2022 (C++), CMake ≥ 3.25, and (soon) vcpkg.
3. Read [docs/PLAN.md](docs/PLAN.md) and [docs/TODO.md](docs/TODO.md).
4. Build scaffold:

```bat
cmake --preset windows-msvc
cmake --build --preset windows-release
```

5. Run tests when available (`MAGICLAUNCHER_BUILD_TESTS`).

## Where to contribute

| Area | Start here |
|------|------------|
| Architecture | [docs/architecture/](docs/architecture/) |
| Features (OAuth, Nexus, modlists…) | [docs/features/](docs/features/) |
| Research / launcher contracts | [docs/research/](docs/research/) |
| RE pipeline | [docs/reverse-engineering/](docs/reverse-engineering/) |
| Installer | [docs/build/windows-installer.md](docs/build/windows-installer.md) |

## Pull requests

- Branch from `main`.
- One concern per PR when possible.
- Update [CHANGELOG.md](CHANGELOG.md) under **Unreleased**.
- Link related issues.
- Describe how you tested (or why not).

## Issues

Use GitHub templates:

- Bug report
- Feature request

For security-sensitive reports (token leaks, RCE), do **not** file a public issue — contact maintainers privately.

## Code of conduct

Be respectful. No harassment, no piracy help, no malicious tooling.
