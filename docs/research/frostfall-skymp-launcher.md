# Research: Frostfall / F02K SkyMP-Launcher

Source: [F02K/SkyMP-Launcher](https://github.com/F02K/SkyMP-Launcher) (MIT) — marketed as Frostfall / SkyMP Launcher for the **self-hostable SkyMP Directory** contract.

## Summary

Electron desktop launcher that talks to a signed **Directory** (catalog + Ed25519). It does not stomp Steam `Data`: Vortex installs into a sandbox; Frostfall builds **one portable MO2 root per Directory/server**, hardlinks from an immutable hash cache, and writes SkyMP `session` from a Directory play ticket. Optional **Client Pack** ZIPs are downloaded from signed addresses with full-trust warnings (SP/Node rights).

## Architecture (adopt / differ)

| Idea | Frostfall | MagicLauncher |
|------|-----------|---------------|
| Isolation | Portable MO2 per server + Vortex sandbox | RuntimeRoot + ContentStore hardlinks (C++) |
| Mod acquisition | Nexus Collection slug via Vortex extension (no archives in Directory) | Import owned packs / RE pipeline; optional later Nexus |
| Trust | Directory Ed25519 + Client Pack fingerprints | Pin hashes in ServerProfile; fail closed |
| Connect | Ticket → `session` field; `profileId` optional | Write `skymp5-client-settings.txt` + isolate PluginsNoLoad |
| Packaging | Electron + electron-builder | Native C++ + Inno Setup |

### Isolation model (from README + contracts)

- Signed modpack manifest: Collection slug, revision, plugins, load order, hashes — **never archives**
- [`vortex-extension/`](https://github.com/F02K/SkyMP-Launcher/tree/main/vortex-extension) → Vortex/Nexus install → receipt under `%APPDATA%\Vortex\skymp\receipts\<serverId>.json`
- Frostfall hardlinks into per-server MO2 (copy fallback)
- Client Pack mod always last in `modlist.txt`; receipts never shared across servers
- Custom Directory: HTTPS, `/api/signing-key`, fingerprint pin; catalog/session/tickets isolated per Directory

### Directory / ticket contract

From [docs/backend-launcher.md](https://github.com/F02K/SkyMP-Launcher/blob/main/docs/backend-launcher.md):

- Verify catalog/server/join-code/modpack with pinned Directory Ed25519 key
- `POST /api/servers/:serverId/play-grants` → base64url ticket → SkyMP **`session`** field (no grant exchange)
- Private deep link: `skymp://join/<code>?directory=<https-url>&fingerprint=<sha256>`

### Config schema highlights

[`launcher.config.schema.json`](https://github.com/F02K/SkyMP-Launcher/blob/main/launcher.config.schema.json): `app`, `directory` (`url`, `publicKey`), `links`, `branding`, `updates`, `tools.mo2` (url+sha256), `security.externalHosts`, `behavior.maxClientPackageBytes`.

## Important repo paths

| Path | Link |
|------|------|
| README | https://github.com/F02K/SkyMP-Launcher/blob/main/README.md |
| Directory contract | https://github.com/F02K/SkyMP-Launcher/blob/main/docs/backend-launcher.md |
| Vortex→MO2 contract | https://github.com/F02K/SkyMP-Launcher/blob/main/docs/modpack-backend-contract.md |
| Config schema | https://github.com/F02K/SkyMP-Launcher/blob/main/launcher.config.schema.json |
| Config instance | https://github.com/F02K/SkyMP-Launcher/blob/main/launcher.config.json |
| electron-builder | https://github.com/F02K/SkyMP-Launcher/blob/main/electron-builder.config.js |
| `src/app/` | https://github.com/F02K/SkyMP-Launcher/tree/main/src/app |
| `runtime/` | https://github.com/F02K/SkyMP-Launcher/tree/main/runtime |
| Vortex extension | https://github.com/F02K/SkyMP-Launcher/tree/main/vortex-extension |

## Lessons for MagicLauncher

1. **Per-server isolation is non-negotiable** — Frostfall’s MO2-per-server matches our RuntimeRoot/profile goal.
2. **Hardlink + hash cache** validates ContentStore design.
3. **Never deploy Vortex into real Skyrim Data** — same as keeping GameRoot pristine.
4. **Client Pack = untrusted full SP/Node code** — show trust UI; pin hashes.
5. Writing **`session`** into existing SkyMP settings is the interop surface (not a custom net stack).
6. Electron is fine for their product; we stay **C++** for toolchain alignment — borrow contracts, not the UI shell.
