# Mod store & modlists

## Goal

Make it easy to **store mods once**, attach them to many server profiles, and edit **modlists** without juggling folders by hand.

## Layout (LauncherHome)

```text
%LocalAppData%\SkyMP-MagicLauncher\
  store\
    blobs\ab\cd\<sha256>          # content-addressed file bytes
    packages\<packageId>\
      manifest.json               # paths → sha256, size, nexus?, source
  modlists\
    <modlistId>.json              # reusable named lists (optional)
  profiles\<profileId>\
    profile.json
    modlist.json                  # this profile’s enabled set + order
    plugins.txt                   # exported Skyrim plugins.txt image
    overrides\                    # mutable settings / auth
```

## Package manifest (sketch)

```json
{
  "id": "pkg_sha256prefix_name",
  "createdAt": "...",
  "source": { "type": "import|nexus|re-pipeline|manual", "uri": null },
  "files": [
    { "relpath": "Data/Foo.esp", "sha256": "...", "size": 1234 }
  ],
  "tags": ["esp", "server:example-rp"]
}
```

## Profile `modlist.json`

```json
{
  "schemaVersion": 1,
  "mode": "manual|server|auto",
  "entries": [
    {
      "packageId": "...",
      "enabled": true,
      "order": 10,
      "pluginNames": ["Foo.esp"],
      "pinned": false,
      "note": "Server recommended"
    }
  ],
  "serverRecommendation": {
    "manifestUrl": null,
    "capturedAt": null,
    "plugins": []
  }
}
```

## UX

- **Library** view: all packages (search, size, refcount)
- **Profile modlist** view: enable/disable, drag reorder, import from server / MO2 / plugins.txt
- **GC**: unused blobs with refcount 0 (confirm)
- Dedup: importing the same ESP twice stores one blob

## Tie-ins

- [mod-sequencer.md](mod-sequencer.md) — apply order → RuntimeRoot
- [load-order.md](load-order.md) — auto / server / manual strategies
- ContentStore Phase 3 in [TODO.md](../TODO.md)
