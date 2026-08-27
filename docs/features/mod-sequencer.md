# Mod sequencer

## Goal

Deterministic pipeline that turns a profile’s **modlist + load-order policy** into a consistent RuntimeRoot (and `plugins.txt`) before launch.

## Pipeline stages

```
1. Resolve profile modlist.json
2. Apply load-order strategy (manual | server | auto) → ordered plugin list
3. Validate masters / missing plugins / edition
4. Plan overlay (hardlinks from ContentStore)
5. Transactional apply to RuntimeRoot
6. Write plugins.txt (+ optional loadorder.txt)
7. Write client settings / auth overrides
8. Emit LaunchReceipt (hashes, versions, timestamp)
```

## Sequencer rules

- Vanilla masters always first (from GameRoot), never replaced by store copies unless edition requires
- Server “Client Pack” / `skymp5-client` / SkyrimPlatform packages ordered by runtime pins, not user drag (unless advanced mode)
- User ESPs cannot insert **before** required masters
- Disabled entries contribute no files and no plugins.txt lines
- Fail closed on missing sha256 or broken hardlink (unless degraded copy mode)

## LaunchReceipt

Stored under `profiles/<id>/receipts/<timestamp>.json` for bug reports and launcher-diff:

- GameRoot fingerprint
- Runtime pins
- Ordered plugins + file hashes
- Settings digest (redacted)
- Sequencer mode used

## Module

`magiclauncher_sequencer` depends on store, overlay, settings, loadorder.

## Acceptance

- [ ] Same modlist + mode → bit-identical plugins.txt (normalized)
- [ ] Rollback on mid-apply failure
- [ ] Receipt generated on every successful Play
