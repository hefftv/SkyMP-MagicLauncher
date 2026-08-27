# Research: community launchers

## Taxonomy

| Type | Tech | Behavior | Examples |
|------|------|----------|----------|
| A. Official closed | Proprietary installer | Steam SE/AE pin; Discord auth | [skymp.net](https://skymp.net/) |
| B. Clone-and-overlay | Electron / NSIS | Detect Steam → clone → SKSE + client pack → settings → SKSE | [FRACTAL skymp-launcher](https://github.com/FRACTAL-GAME-STUDIOS/skymp-launcher) |
| C. RP gatekeeper | Electron + React; SHA-256 parity | Auth, mod parity vs `/mods.json`, tickets, dual settings | [skymp-heavy-rp](https://github.com/vinicius3232/skymp-heavy-rp) `apps/launcher` |
| D. Server browser | Tauri + React | Master list; write settings; asset sync roadmap | [RealHartlMax/skymp-client-launcher](https://github.com/RealHartlMax/skymp-client-launcher) |
| E. Legacy C# | .NET WPF | Download into Data/, Plugins.txt, SKSE | [RedHouseLauncher](https://github.com/Korisss/RedHouseLauncher), [skymp5-launcher](https://github.com/OleksiiKulahin/skymp5-launcher) |
| F. Discord ZIPs | Manual | Copy Data overlay | Closed RP communities |
| G. MO2/Vortex profiles | Mod managers | Isolation analogy; Heavy-RP rejects Collections as parity format | STR docs |
| H. Skyrim Together | Different stack | Not a SkyMP template | Tilted |

## Shared vs server-specific

**Shared (if versions match):** vanilla game, matching SKSE, core SkyrimPlatform/CEF/node, MpClientPlugin, Address Library.

**Server-specific:** settings, modpack bytes + load order, custom UI, auth tickets, version stamps, often client JS revision.

## Runtime black box (what MagicLauncher must recreate)

```
DETECT game path + version
PROVISION RuntimeRoot (clone or link)
FETCH/IMPORT client + mods (user-owned)
VERIFY hashes
OVERLAY into RuntimeRoot
PARITY load order / masters
CONFIGURE skymp5-client-settings.txt
LAUNCH skse64_loader.exe
```

Minimal path (mods already imported): CONFIGURE + LAUNCH only.

## RedHouse paths (C# reference)

From public source:

- Settings: `{Skyrim}\Data\Platform\Plugins\skymp5-client-settings.txt`
- Launch: `{Skyrim}\skse64_loader.exe`
- Extra: `Launcher_Files\`, `%LOCALAPPDATA%\RedHouseLauncher\settings.json`
- Mods downloaded into `{Skyrim}\Data\` with CRC32 checks
- Plugins.txt rewritten under LocalAppData

**MagicLauncher difference:** do not use Steam path as live Data root; use RuntimeRoot.

## Pain points when hopping

1. Plugin / FormID conflicts  
2. SKSE / SP / client JS skew  
3. Save mixing  
4. Gateway vs `server-info-ignore`  
5. Auth silos  
6. Path detection (multi-library Steam; GOG)  
7. Disk cost of full clones  
8. Two updaters fighting one tree  

## What open source teaches vs what needs user packages

**Open source enough for:** overlay contract, settings schema, launch stages, installer UX patterns.

**Needs owned packages for:** exact CDN URLs, custom plugins, dual configs, whether Steam is mutated in-place, proprietary UI, real AV/SmartScreen behavior.
