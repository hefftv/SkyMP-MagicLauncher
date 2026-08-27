# Isolation strategy

## Why not share Steam `Data/`?

RP servers differ in:

- Mod ESP/BSA sets and **load order** (FormID high bytes)
- SKSE plugin sets and Address Library builds
- SkyrimPlatform / `skymp5-client.js` revisions
- UI packs under `Data/Platform/UI`
- Settings and auth tickets

Sharing one `Data/` causes stomping, missing masters, and sync/inventory bugs. Official and community docs emphasize **hash + fixed load order**, not LOOT auto-sort, for parity ([Heavy-RP](https://github.com/vinicius3232/skymp-heavy-rp)).

## Options compared

| Approach | Pros | Cons | Verdict |
|----------|------|------|---------|
| MO2 USVFS | Strong isolation | Hard to drive; opaque; support cost | Later optional export only |
| Junction/hardlink **RuntimeRoot** | Real paths; SKSE-friendly; fast; dedup | Needs NTFS; careful design | **Primary** |
| Full Data copy per server | Simple | Huge disk; slow | Fallback / heavy profiles |
| In-place Steam overlay | Matches some legacy C# launchers | Destroys SP setup; multi-server hell | **Rejected** |

## Primary design: RuntimeRoot + ContentStore

1. Create RuntimeRoot for edition (SE or AE).
2. Link vanilla masters / engine files from GameRoot.
3. Materialize profile files from ContentStore via **hardlinks** (same volume) or junctions.
4. Write mutable overrides as normal files.
5. Launch SKSE with `cwd = RuntimeRoot`.
6. On profile switch: tear down overlay (transactional), apply next, verify.

**Degraded mode:** if linking fails, copy that package and log warning.

## RedHouse precedent

[RedHouseLauncher](https://github.com/Korisss/RedHouseLauncher) already used a `Launcher_Files/` area and `SymlinksUtils` while still targeting a Skyrim path — useful prior art, but MagicLauncher goes further by **never requiring Steam’s tree as the live Data root**.

## Clone vs link vanilla

Community Electron launchers often **clone** the whole Skyrim folder once (safe, disk-heavy). MagicLauncher MVP may:

- **Spike A:** junction RuntimeRoot → GameRoot for read-only vanilla, overlay mods on top  
- **Spike B:** one-time clone of GameRoot into `runtimes\se-base\`, then profile overlays  

Document spike results in this file when decided. Prefer A if Steam DRM/overlay allows running from a junctioned tree; otherwise B.

## Saves

Per-profile `profiles\<id>\saves\` with INI `SLocalSavePath` (or equivalent redirect). Never share saves across incompatible load orders. Server-authoritative characters still mean local saves may be irrelevant for some RP servers — still isolate to avoid SP save corruption.
