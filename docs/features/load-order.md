# Load order strategies

## Goal

Support three ways to set plugin order, without breaking FormID parity for RP servers.

## Modes

| Mode | Source of truth | When to use |
|------|-----------------|-------------|
| **`server`** | Server `manifest.json` / Directory modpack / recommended `plugins.txt` | Default for RP profiles |
| **`manual`** | User drag-drop / edit in UI | Power users; mark profile “parity at own risk” |
| **`auto`** | Heuristic sort (masters → libraries → patches) | Offline / loosely compatible packs only — **never** default for strict RP |

Profile field: `modlist.mode` ∈ `server` | `manual` | `auto`.

## Server recommendation

1. Fetch or import ordered plugin list + CRC/size when available  
2. Snapshot into `modlist.serverRecommendation`  
3. Diff vs current manual list → UI banner “Server order updated”  
4. User chooses **Apply server order** or keep manual override (`pinned` entries stay)

Strict RP: if local CRC ≠ server CRC → block Play (unless `ignoreLoadOrderMismatch` explicitly allowed in profile — discouraged).

## Manual

- Drag reorder in mod sequencer UI  
- Import/export `plugins.txt`  
- Pin entries so server refresh won’t move them  

## Auto (limited)

Heuristic only:

1. Official masters  
2. ESMs  
3. ESLs  
4. ESPs alphabetical within tier **or** simple dependency hints if present  

Show warning: “Auto order may break multiplayer FormIDs.”

## Export targets

- `%LOCALAPPDATA%\Skyrim Special Edition\Plugins.txt` and/or RuntimeRoot-local policy  
- Optional MO2 `plugins.txt` / `loadorder.txt` if profile uses MO2 export  

## Related

- [mod-sequencer.md](mod-sequencer.md)  
- [client-contract.md](../research/client-contract.md) — CRC verification  
