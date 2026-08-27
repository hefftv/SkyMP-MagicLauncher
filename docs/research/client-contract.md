# Research: client contract (build-critical)

Everything MagicLauncher must place correctly before SKSE starts.

Source synthesis: monorepo docs + [client install map](https://github.com/hefftv/skymp-C) research (`DistContentsExpected.json`, `settingsService.ts`, `loadOrderVerificationService.ts`, `authService.ts`, `spVersionCheckService.ts`).

## Required stack

| Component | Location / note |
|-----------|-----------------|
| Skyrim SE/AE | GameRoot / RuntimeRoot |
| SKSE | `skse64_loader.exe` + DLLs matching game build (SE 1.5.x vs AE 1.6.x) |
| SkyrimPlatform | `Data/SKSE/Plugins/SkyrimPlatform.dll` |
| MpClientPlugin | `Data/SKSE/Plugins/MpClientPlugin.dll` |
| Address Library | SE `version-1-5-*.bin` **or** AE `versionlib-1-6-*.bin` (mutually exclusive) |
| SP ini | `Data/SKSE/Plugins/SkyrimPlatform.ini` — e.g. `PluginFolders = Data/Platform/Plugins;Data/Platform/PluginsDev` |
| Platform runtime | `Data/Platform/Distribution/RuntimeDependencies/` (`SkyrimPlatformImpl.dll`, `libnode.dll`, CEF host, GLES/EGL, …) |
| CEF | `Data/Platform/Distribution/CEF/` (pak/locales) |
| Fonts / TS module | `Data/Platform/Fonts/`, `Data/Platform/Modules/skyrimPlatform.ts` |
| skymp5-client | `Data/Platform/Plugins/skymp5-client.js` |
| Client settings | `Data/Platform/Plugins/skymp5-client-settings.txt` |
| Auth persistence | `Data/Platform/PluginsNoLoad/auth-data-no-load` (JSON after `//` prefix) — **isolate per profile** |
| Dev plugins | `Data/Platform/PluginsDev/` (optional hot-reload) |
| Front UI | `Data/Platform/UI/` (`index.html`, `build.js`) — often server-specific |
| Papyrus | `Data/Scripts/MpClientPlugin.pex`, `TESModPlatform.pex` (+ AE-only overrides) |
| Server mods | `Data/*.esp|esm|esl|bsa|…` — CRC/size must match server manifest |
| Load order | `%LOCALAPPDATA%\Skyrim Special Edition\Plugins.txt` (`*Name.esp`) |

Canonical expected dist layout: upstream `unit/DistContentsExpected.json`.

## Settings file format

Filename: `skymp5-client-settings.txt`  
Format: **JSON** (SkyrimPlatform loads `*-settings.txt` as plugin settings).

Accessed in client as `settings["skymp5-client"][…]`.

| Key | Purpose |
|-----|---------|
| `server-ip` / `server-port` | Direct peer fallback (default `127.0.0.1:7777`) |
| `server-master-key` / `master-key` | Master API identity (else `ip:port`) |
| `master` | Gateway URL (default `https://gateway.skymp.net`) |
| `server-info-ignore` | Skip `GET …/serverinfo` |
| `server-public-keys` | Verify signed server-pushed JS |
| `gameData.profileId` | Offline-mode local auth |
| `gameData` (session) | Play session from Master API — do not invent/steal tokens |
| `ignoreLoadOrderMismatch` | Soften load-order hard fail (prefer fail-closed for RP) |

**Auth is not only in settings.** Discord/session material lives under **PluginsNoLoad**. Switching profiles must swap or clear that path or accounts bleed across servers.

## Connect flow (no CLI args)

```
Write skymp5-client-settings.txt
  → Launch SKSE → SkyrimPlatform loads Plugins/*.js + *-settings.txt
  → SettingsService.getTargetPeer()
       Prefer Master: GET {master}/api/servers/{masterKey}/serverinfo (+ optional X-Session)
       Else: server-ip + server-port
  → NetworkingService.connect(host, port)  // UDP, default 7777
  → AuthService: Discord via master OR offline profileId
  → LoadOrderVerificationService: GET …/manifest.json
       compare Game.getModName / CRC / size vs server mods
```

Related ports (server): game UDP `port` (7777); UI HTTPS ≈ `port+1`; CEF DevTools 9000 on client.

Launcher job = mutate settings (+ swap profile artifacts) → start `skse64_loader.exe`.  
**In-game server switching without restart is unreliable** — settings load with SP plugins.

## Launch executable

Start **`skse64_loader.exe`**, not `SkyrimSE.exe` directly.  
Working directory = RuntimeRoot so relative `Data/` resolves.

## Version skew (profile pins) — fail closed

| Pin | Why |
|-----|-----|
| `SkyrimSE.exe` build | Official often wants **1.6.1170**; GOG unsupported on skymp.net |
| SKSE | Must match game build |
| Address Library set | SE vs AE bins differ |
| SkyrimPlatform | Client can `requiredVersion`-check (e.g. SP 2.9.x) and quit to menu |
| `skymp5-client.js` | Protocol / gamemode hooks; RP forks diverge under same filename |
| Front UI | Server-branded CEF |
| Mod CRC32 + size + order | In-game verification against master `manifest.json` |

## Load order / mods

- Prefix enabled plugins with `*` in `Plugins.txt`
- Vanilla masters stay from GameRoot (`Skyrim.esm`, `Update.esm`, `Dawnguard.esm`, `HearthFires.esm`, `Dragonborn.esm`)
- Server `manifest.json` is source of truth for filename + size + CRC32
- OSS client **verifies** mods; it does **not** fully replace a dedicated downloader — MagicLauncher / importer must install packs
- Do not LOOT-sort RP packs (FormID high-byte depends on order)

## Why communities “reinstall”

1. ESP/BSA/load-order identity  
2. Full asset packs not in OSS auto-fetch  
3. SP / client ABI lockstep  
4. Forked `skymp5-client.js`  
5. Custom SKSE plugins / SE↔AE  
6. Custom UI + SP plugins  
7. `server-public-keys` trust material  
8. Master key / private gateway / offline auth  
9. Sticky `PluginsNoLoad` auth  

## Optional second config / auth planes

Some RP stacks also write `skymp_config.json` (Heavy-RP ADR-012). Capture in profile `extraSettings` / provenance notes when found in RE.

**Frostfall Directory-managed** ([frostfall-skymp-launcher.md](frostfall-skymp-launcher.md)):

- Settings: `launchMode: "directory-managed"`, `server-ip`, `server-port`, optional Client Pack fields
- Auth: `PluginsNoLoad/auth-data-no-load.js` as `//{"session":"<ticket>",...}` — **not** the settings file

**Classic Master API** (Alduinak / `generate_client_settings`): `master`, `server-master-key`, offline `gameData.profileId`.

ServerProfile must declare which auth plane a server uses.

## State paths MagicLauncher must profile-isolate

| Path | Why |
|------|-----|
| `Data/Platform/Plugins/skymp5-client-settings.txt` | Connection |
| `Data/Platform/PluginsNoLoad/` | Auth sessions |
| `Data/Platform/Plugins/` + `UI/` | Client + front |
| `Data/SKSE/Plugins/` | SP + AddressLib + extras |
| `%LOCALAPPDATA%\Skyrim Special Edition\Plugins.txt` | Load order |
| Profile saves dir | Avoid SP save corruption |
