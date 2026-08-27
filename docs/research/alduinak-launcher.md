# Research: Alduinak launcher (`skymp5-launcher`)

Sources (2026-08-27 crawl):

- Tree: [MesaIndigoRoleplay/alduinak/skymp5-launcher](https://github.com/MesaIndigoRoleplay/alduinak/tree/main/skymp5-launcher)
- Parent monorepo: [MesaIndigoRoleplay/alduinak](https://github.com/MesaIndigoRoleplay/alduinak) (fork of [Alduinak-RP/alduinak](https://github.com/Alduinak-RP/alduinak) → [skyrim-multiplayer/skymp](https://github.com/skyrim-multiplayer/skymp))
- Credited upstream launcher: [F02K/SkyMP-Launcher](https://github.com/F02K/SkyMP-Launcher)
- Player installers: [https://alduinak.com/](https://alduinak.com/)
- Default API: `https://api.alduinak.com`

Focus: interop contracts MagicLauncher can reuse (settings, auth path, isolation, APIs)—not Alduinak branding.

---

## 1. Summary

Alduinak Launcher is a **Windows Electron + NSIS** desktop app (`alduinak-launcher` **2.1.10**, Electron 41, MIT; authors **F02K and Suraru**) living **inside the SkyMP monorepo** as `skymp5-launcher/`. It is an **operator-backend** launcher: one hardcoded/env `API_URL`, Discord login via that backend, client ZIP + compiled MO2 modpack manifest, isolated game copy under a single `baseDir`, launch through portable MO2 → SKSE.

It is **not** a multi-Directory browser. Server list comes from `GET /api/servers` on the Alduinak backend; switching is an index into that list, not a separate runtime root per foreign server.

Operator rebuild path (monorepo README): Server Manager → Launcher tab → Rebuild → `build/launcher/AlduinakLauncher.exe`, often served as `api.alduinak.com/download/AlduinakLauncher.exe`.

**Stack overview**

| Layer | Role |
|-------|------|
| `src/main.js` | Window, IPC, OAuth poll, isolate/copy game, install, settings write, launch |
| `src/preload.js` | `contextBridge` → `window.electronAPI` |
| `src/config.js` | `apiUrl`, Nexus OAuth/SSO defaults |
| `src/mo2.js` | Portable MO2 + sha256 manifest replay |
| `src/nexus.js` | Nexus key / OAuth / premium downloads |
| `src/serverFiles.js` | Operator export: plugins + `.pex` zip matching client load order |
| `src/ini.js` | SkyrimPrefs.ini |
| `installer.nsh` | Refuse/wait if launcher EXE still running during NSIS update |

---

## 2. How it relates to F02K / SkyMP-Launcher

| | Alduinak `skymp5-launcher` | Current [F02K/SkyMP-Launcher](https://github.com/F02K/SkyMP-Launcher) (Frostfall README) |
|--|----------------------------|----------------------------------------------------------------------------------------|
| Credit | README: “Original by the SkyMP team” → F02K; `package.json` authors F02K + Suraru | Same lineage, evolved product |
| Trust model | Operator HTTPS API (`api.alduinak.com`) | Signed **Directory** catalog + Ed25519 tickets; pin custom Directory |
| Auth | Discord via operator `/api/users/login-discord*`; seed `PluginsNoLoad` | Directory ticket → SkyMP `session`; no operator grant exchange |
| Mods | Backend **compiled install-manifest** (archives + sha256 + file directives); Nexus SSO optional | Signed modpack = Nexus **Collection** slug/revision/hashes; Vortex extension installs; hardlink into portable MO2 |
| Isolation | One `baseDir` (default `C:\Alduinak`): MO2 root + `<base>\skyrim` | **One portable MO2 root per Directory/server identity**; Vortex sandboxed away from real `Data` |
| Client pack | `GET /api/files/zip` + version tag | Directory-signed Client Pack binding; hash/identity checks; full-trust warning |
| Multi-server | Index into one backend’s `/api/servers` | Catalog + private `skymp://join/...` links; cache/session isolated **per Directory** |

**Interop takeaway:** Treat Alduinak as the mature **single-operator Electron+MO2** reference (settings/auth/isolate paths). Treat current F02K Frostfall as the **multi-Directory / signed catalog** direction. MagicLauncher multi-server work should steal Alduinak’s **on-disk contracts** and Frostfall’s **per-identity isolation**, not assume Alduinak’s single `API_URL` scales to foreign RP servers.

---

## 3. Isolation model (`baseDir`, `isolatedGame`, MO2 portable)

### Layout

Default install root: **`C:\Alduinak`** (`DEFAULT_BASE_DIR`).

```
<baseDir>                    # MO2 portable root (ModOrganizer.exe, mods/, downloads/, profiles/)
  portable.txt               # required; else MO2 uses registry instance
  ModOrganizer.ini
  profiles\Alduinak\         # single managed profile
  mods\
  downloads\
  skyrim\                    # isolated game copy (when isolatedGame)
    SkyrimSE.exe
    Data\...
    vanilla-copy-complete.json
```

`mo2.setRootProvider(() => store.baseDirPath || DEFAULT_BASE_DIR)`. If no custom root, legacy fallback was `%LOCALAPPDATA%\Alduinak\MO2`.

### `isolatedGame` (store bool, default **true**)

- **On + ready:** `effectiveGamePath()` = `<baseDir>\skyrim` (must contain `SkyrimSE.exe`).
- **Off / not ready:** `effectiveGamePath()` = user’s `skyrimPath` (Steam/GOG/registry detect).
- Legacy game path key: `gameDirPath` → else `%LOCALAPPDATA%\Alduinak\GameDir`.

Creating the isolated copy (`game:createIsolated`) copies vanilla from `skyrimPath` into `<base>\skyrim`, then forces `isolatedGame=true` and `mo2Enabled=true`. Completion uses `vanilla-copy-complete.json` (or masters present).

### `mo2Enabled` (default **true**)

- Launch via managed portable MO2 SKSE shortcut (not naked `SkyrimSE.exe`).
- Install path: replay `/api/install-manifest` into MO2 mods + profile `modlist.txt` / `plugins.txt`.
- Direct mode: client ZIP into game root + rewrite `%LOCALAPPDATA%\...\Plugins.txt`.

### Non-portable vs portable behavior

| Concern | Isolated (`<base>\skyrim`) | Live Steam/GOG `skyrimPath` |
|---------|----------------------------|-----------------------------|
| CC content | Not copied into isolate | Quarantined to `disabled CC mods` if not in server load order |
| Overwrite / rogue mods | MO2 `cleanOverwrite` + `enforceModRules` on launch | Direct `plugins.txt` sync |
| Vanilla repair | Can re-copy from original `skyrimPath` | N/A |

**Interop:** Alduinak proves a clean **RuntimeRoot = isolated clone + MO2 overlay**. For multi-server, that pattern must be **per server identity**, not one global `C:\Alduinak`.

---

## 4. Client settings: offline vs online (exact)

Path (always under **effective** game root):

`{gameRoot}/Data/Platform/Plugins/skymp5-client-settings.txt`

JSON file. Writer (`writeClientSettings`) starts mostly fresh each launch but **preserves hotkey keys** from the previous file: `chatFocusKeyCodes`, `freeCursorKeyCode`, `housingMenuKeyCode`, `factionMenuKeyCode`, `interactMenuKeyCode`, `personalMenuKeyCode`, `voicePushToTalkKeyCode`, `adminMenuKeyCode`.

Active server entry supplies `address` / `port` → `server-ip` / `server-port`. Mode comes from `GET /api/serverinfo` (`offlineMode`, `masterUrl`, `masterKey`). If `serverInfo` is missing, code defaults to **online** (`offlineMode ?? false`).

### Offline (`serverInfo.offlineMode === true`)

```json
{
  "server-ip": "...",
  "server-port": 7777,
  "master": "",
  "server-master-key": null,
  "gameData": { "profileId": 12345 }
}
```

- `master` / `server-master-key` still set from serverInfo (`''` / `null` when absent).
- `gameData.profileId` = store `gameProfileId` (Discord login’s `masterApiId`). Missing profileId → throw; launch blocked.
- Does **not** write `auth-data-no-load.js` in this branch.

### Online (`offlineMode === false`, or serverInfo unavailable → treated online)

```json
{
  "server-ip": "...",
  "server-port": 7777,
  "master": "https://api.alduinak.com/",
  "server-master-key": "<key>"
}
```

- No `gameData` in the settings object from this writer.
- Session credentials go to PluginsNoLoad (below).
- Launch gate requires `gameSession` + `discordUser` + `gameProfileId` or Play is blocked (“in-game auth menu”).

Also ensures dirs: `Data/Platform/PluginsDev`, `Data/Platform/PluginsNoLoad` (avoids SP “code 2” crash).

---

## 5. Auth via `PluginsNoLoad` path

### Discord login (launcher)

1. Open `{apiUrl}/api/users/login-discord?state=<hex>`.
2. Poll `{apiUrl}/api/users/login-discord/status?state=...` (2s, 5 min).
3. On success: store `token` → `gameSession`, `masterApiId` → `gameProfileId`, Discord display → `discordUser`.
4. Fire-and-forget `POST /api/users/me/hwid` with Bearer token.

### Seed file (online launch / settings write)

Path:

`{gameRoot}/Data/Platform/PluginsNoLoad/auth-data-no-load.js`

On-disk format: **JS comment prefix + JSON** (SkyMP client convention):

```text
//{...RemoteAuthGameData...}
```

Exact object written:

```json
{
  "session": "<gameSession>",
  "masterApiId": <gameProfileId>,
  "discordUsername": "<username|tag|null>",
  "discordDiscriminator": null,
  "discordAvatar": "<avatar|null>"
}
```

Only written when all of `session`, `discordUser`, and `profileId` are present.

### Logout

Clears store auth keys and writes:

```text
//null
```

so the in-game client treats auth as empty and shows Discord OAuth again.

### Pre-launch online check

`POST /api/launch-check` with header `x-session: <gameSession>` and body `{ filesVersion, plugins }` — fail-closed on version/load-order mismatch when backend answers; fail-open if backend unreachable (game server still enforces).

**Interop:** Same PluginsNoLoad contract as OSS `authService` / MagicLauncher client-contract research. Multi-server **must swap or clear this file per profile** or accounts bleed.

---

## 6. Persistent store keys

`electron-store` (userData). README table plus keys used in `main.js`:

| Key | Type | Purpose |
|-----|------|---------|
| `skyrimPath` | string | Source Skyrim SE install (Steam/GOG/etc.) |
| `baseDirPath` | string | Alduinak base: MO2 root; game at `<base>\skyrim` |
| `gameDirPath` | string | Legacy isolated game path |
| `isolatedGame` | boolean | Prefer isolated copy when ready (default `true`) |
| `mo2Enabled` | boolean | Launch/install via portable MO2 (default `true`) |
| `activeServerIndex` | number | Index into `cachedServers` |
| `cachedServers` | array | Last `/api/servers` list (offline UI fallback) |
| `filesVersion` | string | Installed client files version tag |
| `installedRootHash` | string | Manifest `rootHash` of installed game-root components |
| `modpackState` | string | e.g. `ready` / `failed` |
| `discordUser` | object | `{ username, tag, avatar }` for UI |
| `gameProfileId` | number | Stable `masterApiId` / offline `profileId` |
| `gameSession` | string | Play-session token |
| `nexusApiKey` | string | Legacy Nexus API key |
| `nexusOauth` | object | `{ accessToken, refreshToken, expiresAt }` |
| `nexusUser` | object | `{ name, isPremium }` |
| `forcedDefaultsApplied` | boolean | One-shot server graphics defaults |
| `resolutionMigrated` | boolean | One-shot prefs resolution migration |

User-editable via settings IPC allowlist: `skyrimPath`, `baseDirPath`, `activeServerIndex`, `mo2Enabled`, `isolatedGame`.

---

## 7. Backend API endpoints

Base: `config.apiUrl` → default [`https://api.alduinak.com`](https://api.alduinak.com). Override with `API_URL` (dev `.env` / process env).

| Method | Path | Purpose | Link |
|--------|------|---------|------|
| GET | `/api/servers` | Server list (`address`, `port`, …) | [https://api.alduinak.com/api/servers](https://api.alduinak.com/api/servers) |
| GET | `/api/status` | Online/offline + player count | [https://api.alduinak.com/api/status](https://api.alduinak.com/api/status) |
| GET | `/api/serverinfo` | Name, max players, lock, `offlineMode`, `masterUrl`/`masterKey`, `loadOrder`, …; optional session header | [https://api.alduinak.com/api/serverinfo](https://api.alduinak.com/api/serverinfo) |
| GET | `/api/news` | News cards | [https://api.alduinak.com/api/news](https://api.alduinak.com/api/news) |
| GET | `/api/modlist` | Mod list + Nexus links | [https://api.alduinak.com/api/modlist](https://api.alduinak.com/api/modlist) |
| GET | `/api/metrics` | Perf stats | [https://api.alduinak.com/api/metrics](https://api.alduinak.com/api/metrics) |
| GET | `/api/files/version` | Client files version tag | [https://api.alduinak.com/api/files/version](https://api.alduinak.com/api/files/version) |
| GET | `/api/files/zip` | Client files ZIP | [https://api.alduinak.com/api/files/zip](https://api.alduinak.com/api/files/zip) |
| GET | `/api/install-manifest` | Compiled MO2 modpack manifest | [https://api.alduinak.com/api/install-manifest](https://api.alduinak.com/api/install-manifest) |
| GET | `/api/nexus-downloads` | Browser page of file-pinned Nexus links | [https://api.alduinak.com/api/nexus-downloads](https://api.alduinak.com/api/nexus-downloads) |
| GET | `/api/version` | Launcher auto-update metadata | [https://api.alduinak.com/api/version](https://api.alduinak.com/api/version) |
| GET | `/api/users/login-discord` | Start Discord OAuth (opened in browser) | [https://api.alduinak.com/api/users/login-discord](https://api.alduinak.com/api/users/login-discord) |
| GET | `/api/users/login-discord/status` | Poll completed session | [https://api.alduinak.com/api/users/login-discord/status](https://api.alduinak.com/api/users/login-discord/status) |
| POST | `/api/users/me/hwid` | Report HWID (Bearer session) | — |
| POST | `/api/launch-check` | Pre-launch filesVersion + plugins gate (`x-session`) | — |

**Server lock:** if `serverinfo.locked === true`, Play disabled unless Discord ID ∈ `lockedAllowList`.

---

## 8. Important files (hyperlinks)

Base: `https://github.com/MesaIndigoRoleplay/alduinak/blob/main/skymp5-launcher/`

| File | Role |
|------|------|
| [README.md](https://github.com/MesaIndigoRoleplay/alduinak/blob/main/skymp5-launcher/README.md) | Product docs: settings formats, store keys, API table |
| [package.json](https://github.com/MesaIndigoRoleplay/alduinak/blob/main/skymp5-launcher/package.json) | Electron app id, NSIS → `../build/launcher`, `AlduinakLauncher.exe` |
| [installer.nsh](https://github.com/MesaIndigoRoleplay/alduinak/blob/main/skymp5-launcher/installer.nsh) | Block/wait if launcher process still running |
| [src/main.js](https://github.com/MesaIndigoRoleplay/alduinak/blob/main/skymp5-launcher/src/main.js) | Isolation, auth, settings write, install, launch pipeline |
| [src/preload.js](https://github.com/MesaIndigoRoleplay/alduinak/blob/main/skymp5-launcher/src/preload.js) | Renderer IPC surface |
| [src/config.js](https://github.com/MesaIndigoRoleplay/alduinak/blob/main/skymp5-launcher/src/config.js) | `API_URL`, Nexus OAuth defaults (`skyrp`) |
| [src/mo2.js](https://github.com/MesaIndigoRoleplay/alduinak/blob/main/skymp5-launcher/src/mo2.js) | Portable MO2 + manifest install + launch |
| [src/nexus.js](https://github.com/MesaIndigoRoleplay/alduinak/blob/main/skymp5-launcher/src/nexus.js) | Nexus auth/downloads |
| [src/serverFiles.js](https://github.com/MesaIndigoRoleplay/alduinak/blob/main/skymp5-launcher/src/serverFiles.js) | Server-side plugin/scripts export for load-order parity |
| [src/ini.js](https://github.com/MesaIndigoRoleplay/alduinak/blob/main/skymp5-launcher/src/ini.js) | Prefs INI |
| [src/renderer/index.html](https://github.com/MesaIndigoRoleplay/alduinak/blob/main/skymp5-launcher/src/renderer/index.html) | UI shell |
| [src/renderer/renderer.js](https://github.com/MesaIndigoRoleplay/alduinak/blob/main/skymp5-launcher/src/renderer/renderer.js) | UI logic / API calls |
| [src/renderer/styles.css](https://github.com/MesaIndigoRoleplay/alduinak/blob/main/skymp5-launcher/src/renderer/styles.css) | Theme |

Monorepo context (operator rebuild / backend):

| Path | Role |
|------|------|
| [README.md](https://github.com/MesaIndigoRoleplay/alduinak/blob/main/README.md) | Fork setup: dist client/server, `skymp5-backend`, `server-manager` Launcher rebuild, nginx |
| `skymp5-backend/` | Operator API the launcher talks to |
| `server-manager/` | Rebuild launcher + update client bucket |

---

## 9. Lessons for MagicLauncher multi-server

1. **Reuse Alduinak’s file contracts, not its single-API UX.** Offline `gameData.profileId` vs online `master` + `server-master-key` + `auth-data-no-load.js` is the shared SkyMP client surface; MagicLauncher already documents this in `client-contract.md`.

2. **Isolate RuntimeRoot per server identity.** Alduinak’s `baseDir` + `<base>\skyrim` + portable MO2 is the right shape; one global `C:\Alduinak` cannot host conflicting modpacks/auth. Prefer Frostfall’s “one MO2 root per Directory/server” scaling.

3. **Always rewrite settings + PluginsNoLoad on Play.** Hotkeys may be preserved; everything else (peer, master, session) must be server-scoped. Logout/`//null` pattern prevents sticky sessions.

4. **Auth silos.** Operator Discord poll + `launch-check` is Alduinak-specific. Foreign servers will use gateway tickets, offline profileId, or other masters—adapters must map into the same on-disk auth file shape.

5. **Load-order authority.** Server `loadOrder` / manifest CRC gate is non-negotiable; Alduinak’s MO2 enforce + `serverFiles` export shows client↔server plugin identity is the hard problem, not the Electron chrome.

6. **Client pack vs modpack.** Separate versioned client ZIP (`files/version` + zip) from modpack (`install-manifest` / Nexus). Multi-server profiles need independent stamps for both.

7. **Do not mutate Steam as live Data when hopping.** Isolated copy (or hardlink cache → MO2) matches MagicLauncher’s RuntimeRoot goal; live-path mode is a fallback with CC quarantine pain.

8. **Installer update hygiene.** `installer.nsh` wait/abort while EXE running is worth copying for any NSIS auto-update path.

9. **Taxonomy slot:** Alduinak ≈ community Type **B/G hybrid** (clone-and-overlay + managed portable MO2) with a private operator API—excellent reference for **parity launch**, weak reference for **cross-community discovery** (that’s F02K Directory / RealHartlMax browser territory).
