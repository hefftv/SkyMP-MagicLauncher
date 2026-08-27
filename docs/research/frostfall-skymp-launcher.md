# Research: Frostfall / F02K SkyMP-Launcher

Source crawl: [F02K/SkyMP-Launcher](https://github.com/F02K/SkyMP-Launcher) (`main`), MIT, Electron/TypeScript (`skymp-launcher` ~2.0). Branding still says “Frostfall” in schema `$id` / update URLs; public repo is **SkyMP-Launcher**.

See also: [external-links.md](external-links.md), [client-contract.md](client-contract.md), [alduinak-launcher.md](alduinak-launcher.md).

## Summary

Directory-contract Electron launcher: trusts one pinned HTTPS Directory (Ed25519), verifies signed catalogs, exchanges Discord auth for **play tickets**, and launches Skyrim through a **per-server portable MO2** instance. Nexus Collections never ship as archives from the Directory—only slug/revision/hashes; a bundled **Vortex extension** installs into sandboxed Vortex user-data and writes a receipt that Frostfall materializes via an immutable **mod-cache** (hardlink, copy fallback). Optional **Client Packs** download from the server’s signed pack port (no redirects), verify Directory hash + server identity signature + file hashes, install as last mod `SkyMP Server Client Pack`, and always require an explicit full-trust dialog.

## Critical interop detail (settings vs auth)

README says the ticket goes to SkyMP’s `session` field. **Code path** (`src/app/main.ts` → `writeClientSettings`):

| File | Contents |
|------|----------|
| `Data/Platform/Plugins/skymp5-client-settings.txt` | Connection JSON only (see below) |
| `Data/Platform/PluginsNoLoad/auth-data-no-load.js` | `//{"session":"<ticket>","profileId":N?}` |

Do **not** put the play-grant ticket into `skymp5-client-settings.txt`. MagicLauncher must isolate **PluginsNoLoad** per profile the same way.

### Settings JSON fields (directory-managed)

| Field | Notes |
|-------|--------|
| `launchMode` | `"directory-managed"` |
| `server-ip` | Directory descriptor `address` |
| `server-port` | Descriptor `gamePort` |
| `client-pack-version` | Only if Client Pack attested |
| `client-pack-manifest-sha256` | Directory binding hash when pack present |

### Play grant

- `POST /api/servers/:serverId/play-grants` → `{ ticket }` (base64url)
- Stored encrypted per server (`safeStorage` + `electron-store`)
- `profileId` optional; game server owns authoritative local profile

## Architecture vs MagicLauncher

| Idea | Frostfall | MagicLauncher |
|------|-----------|---------------|
| Isolation | Portable MO2 per server + Vortex sandbox | RuntimeRoot + ContentStore hardlinks (C++) |
| Mod acquisition | Nexus Collection via Vortex (no archives in Directory) | Import owned packs / RE pipeline |
| Trust | Directory Ed25519 + Client Pack fingerprints | Pin hashes in ServerProfile; fail closed |
| Connect | Ticket → PluginsNoLoad `session`; settings = IP/port | Same split; classic Master API profiles too |
| Launch | `ModOrganizer.exe -p Frostfall run -e SKSE` | Direct `skse64_loader.exe` cwd=RuntimeRoot |
| Packaging | electron-builder NSIS | C++ + Inno Setup |

### Isolation model

- Instance id: `sha256(directoryFingerprint \0 serverKey \0 server.identity.fingerprint)`
- MO2 root: `%userData%/server-instances/<instanceId>/mo2` (never under GameRoot)
- Profile name **`Frostfall`**; marker `.skymp-instance.json`
- Vortex receipt (code): `%LOCALAPPDATA%\SkyMP\VortexBridge\receipts\<instanceId>.json` (docs also mention older `%APPDATA%\Vortex\skymp\receipts\`)
- Mod cache: `%userData%/mod-cache/<treeSha256>` → hardlink into `mods/<name>`
- Client Pack receipts: `%userData%/servers/<serverId>/client-pack/` (not shared across servers)
- Changing Directory clears Discord session, server sessions, profileIds, join codes, cached servers
- Deep link: `skymp://join/<code>?directory=<https-url>&fingerprint=<sha256>`

### Directory endpoints (signed catalog vs auth)

Signed GETs verify `x-skymp-signature`. Auth/play use Bearer session.

- `/api/signing-key`, `/api/servers`, `/api/join/:code`
- `/api/auth/discord/start|status`, `/api/auth/session`
- `POST /api/servers/:id/play-grants`
- `/api/servers/:id/modpack`

### Client Pack trust

- Binding: `clientPack.{ port, version, clientApiVersion: 1, manifestSha256 }`
- Fetch `http://<address>:<port>/api/client-pack/{manifest|archive}` — **redirects forbidden**
- Required entry `Platform/Plugins/skymp-server-extension.js`; permission `full-skyrim-platform`
- Full-trust warning before download/repair **and** every play start

### Config schema

[`launcher.config.schema.json`](https://github.com/F02K/SkyMP-Launcher/blob/main/launcher.config.schema.json): `app`, `directory` (`url`, `publicKey`, filters), `links`, `branding`, `updates`, `tools.mo2` (url+sha256), `security.externalHosts`, `behavior.maxClientPackageBytes`.

## Important repo paths

| Path | URL |
|------|-----|
| README | https://github.com/F02K/SkyMP-Launcher/blob/main/README.md |
| Directory contract | https://github.com/F02K/SkyMP-Launcher/blob/main/docs/backend-launcher.md |
| Vortex→MO2 contract | https://github.com/F02K/SkyMP-Launcher/blob/main/docs/modpack-backend-contract.md |
| Config schema | https://github.com/F02K/SkyMP-Launcher/blob/main/launcher.config.schema.json |
| Config instance | https://github.com/F02K/SkyMP-Launcher/blob/main/launcher.config.json |
| `src/app/main.ts` | https://github.com/F02K/SkyMP-Launcher/blob/main/src/app/main.ts |
| `src/app/directory.ts` | https://github.com/F02K/SkyMP-Launcher/blob/main/src/app/directory.ts |
| `src/app/vortex-mo2.ts` | https://github.com/F02K/SkyMP-Launcher/blob/main/src/app/vortex-mo2.ts |
| `src/app/client-pack.ts` | https://github.com/F02K/SkyMP-Launcher/blob/main/src/app/client-pack.ts |
| `src/app/schemas.ts` | https://github.com/F02K/SkyMP-Launcher/blob/main/src/app/schemas.ts |
| Vortex extension | https://github.com/F02K/SkyMP-Launcher/tree/main/vortex-extension |
| `runtime/` | https://github.com/F02K/SkyMP-Launcher/tree/main/runtime |
| electron-builder | https://github.com/F02K/SkyMP-Launcher/blob/main/electron-builder.config.js |

## External bookmarks

| Topic | URL |
|-------|-----|
| Official Directory (config example) | https://skyservers.online |
| Updates feed (config example) | https://api.frostfall.online/launcher-updates |
| MO2 2.5.2 pin | https://github.com/ModOrganizer2/modorganizer/releases/download/v2.5.2/Mod.Organizer-2.5.2.exe |

## Lessons for MagicLauncher

**Adopt:** per-server identity isolation; fail-closed hashes; CAS + hardlinks; settings vs PluginsNoLoad split; Client Pack trust UX; no redirects on sensitive downloads; validated config schemas.

**Do not copy blindly:** MO2-centric launch vs RuntimeRoot+SKSE; Vortex dependency; `launchMode: "directory-managed"` vs classic Master API (`master`, `server-master-key`, `gameData`) — profiles must declare which auth plane.
