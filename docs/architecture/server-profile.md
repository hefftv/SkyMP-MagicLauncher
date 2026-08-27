# ServerProfile contract

Canonical schema: [`../../schemas/server-profile.schema.json`](../../schemas/server-profile.schema.json)

This is the bridge between the **RE pipeline** and the **launcher**.

## Example

```json
{
  "schemaVersion": 1,
  "id": "example-rp",
  "displayName": "Example RP",
  "edition": "SE",
  "server": {
    "host": "play.example.com",
    "port": 7777,
    "master": "https://gateway.skymp.net",
    "masterKey": null,
    "serverInfoIgnore": false,
    "settingsTemplate": "skymp5-client-settings"
  },
  "runtime": {
    "skse": "2.2.x",
    "skyrimPlatform": null,
    "skympClient": null,
    "gameBuildHint": "1.6.1170"
  },
  "content": {
    "packages": [
      { "id": "base-mods", "root": "content/Data", "kind": "data" },
      { "id": "skse-plugins", "root": "content/SKSE", "kind": "skse" }
    ],
    "pluginsTxt": "content/Plugins.txt",
    "loadOrder": []
  },
  "launch": {
    "executable": "skse64_loader.exe",
    "workingDirectory": ".",
    "args": []
  },
  "provenance": {
    "sampleId": null,
    "sourceArchiveSha256": null,
    "extractedAt": null,
    "notes": "Hand-authored or imported"
  },
  "acceptance": {
    "status": "draft",
    "gaps": []
  }
}
```

## Mapping to `skymp5-client-settings.txt`

When activating a profile, write JSON (as `.txt`) roughly:

```json
{
  "server-ip": "<server.host>",
  "server-port": "<server.port>",
  "master": "<server.master>",
  "server-master-key": "<server.masterKey or host:port>",
  "server-info-ignore": false,
  "server-public-keys": {},
  "ignoreLoadOrderMismatch": false
}
```

If `serverInfoIgnore` is true, set `"server-info-ignore": true` so the client skips public Master API `serverinfo`.

Do **not** persist stolen sessions/tokens into profiles. Auth lives under `Data/Platform/PluginsNoLoad/` at runtime — isolate that directory per profile (see [../research/client-contract.md](../research/client-contract.md)).

## State paths (per profile)

| Relative / special path | Role |
|-------------------------|------|
| `Data/Platform/Plugins/skymp5-client-settings.txt` | Connection JSON |
| `Data/Platform/PluginsNoLoad/` | Auth sticky state |
| `content/Plugins.txt` → LocalAppData or RuntimeRoot policy | Load order |
| Manifest mods with `crc32` + `size` | Parity with server `manifest.json` |

## Acceptance statuses

| Status | Meaning |
|--------|---------|
| `draft` | Incomplete inventory |
| `good-enough` | Can deploy + launch + connect checklist passes |
| `blocked` | Missing pack files / unknown loader / legal gap |

## Load order

Prefer explicit `pluginsTxt` file content. `loadOrder` array is a normalized view for diffs. RP packs must keep **server-defined order** for FormID parity — do not run LOOT as part of activate.
