# Launcher / pack change sensing

## Goal

Detect what changed between downloaded launchers, client packs, or profile snapshots so users (and MagicLauncher) can update safely without blind overwrites.

## Inputs

| Artifact | Examples |
|----------|----------|
| Owned launcher packages | ZIPs/EXEs under `samples/` (RE pipeline) |
| ContentStore packages | sha256 trees |
| Profile receipts | LaunchReceipts, server recommendations |
| Remote manifests | `mods.json`, Directory modpack, `/api/files/version` |

## Diff kinds

1. **File tree diff** — path added/removed/changed (sha256)  
2. **Plugin order diff** — plugins.txt / loadOrder array  
3. **Runtime pin diff** — SKSE / SP / client.js versions  
4. **Settings schema diff** — keys present in skymp5-client-settings  
5. **Auth plane diff** — master-api vs directory vs offline  
6. **Launcher chrome diff** — UI-only (ignore for game parity)

## Pipeline

Reuse [RE pipeline](../reverse-engineering/pipeline.md) stage `05-diff`:

```
inventory A + inventory B
  → files.csv set-diff
  → plugins order LCS/diff
  → classify: shared-base | server-specific | launcher-chrome
  → report: docs or UI “What changed”
```

## In-app UX

- **Compare profiles** — A vs B disk usage and unique packages  
- **Compare receipts** — last Play vs previous Play  
- **Update available** — remote version/hash ≠ local `installedRootHash` / package set  
- Color: breaking (CRC/order/runtime) vs soft (docs/UI)

## Storage

```text
profiles/<id>/diffs/<timestamp>.json
samples/quarantine/<id>/profiles/.../diff-vs-<other>.md
```

## Acceptance

- [ ] Diff two inventories produces stable JSON report  
- [ ] UI shows breaking vs soft changes  
- [ ] Update path can apply only changed packages (Phase 5)
