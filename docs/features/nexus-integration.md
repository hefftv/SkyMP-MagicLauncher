# Nexus Mods integration

## Goal

Let users (and later server manifests) pull mods from [Nexus Mods](https://www.nexusmods.com/) with a logged-in API key / SSO, while **never deploying into Steam GameRoot**. Downloads land in ContentStore; activation uses RuntimeRoot hardlinks.

## What we will and will not do

| Do | Don't |
|----|--------|
| Validate Nexus API key / OAuth | Redistribute paid/premium archives |
| Download with user consent + ToS acceptance | Bypass Nexus premium/rate limits |
| Track file id + version + sha256 in modlist | Silent background scraping |
| Optional Vortex-bridge later (Frostfall pattern) | Require Vortex for MVP |

## MVP (Phase N)

1. User pastes Nexus API key (or completes SSO when we register an app)
2. Launcher validates key (`/v1/users/validate` or current Nexus API)
3. User adds mods by Nexus file URL / game+mod+file ids (Skyrim SE game domain)
4. Download to staging → hash → ContentStore package
5. Attach package to active ServerProfile modlist
6. Show premium vs free status; fail clearly on 403

## Later (align with Frostfall)

- Collection slug + pinned revision from server recommendation
- Optional hand-off to Vortex extension for FOMOD (sandbox game path only)
- Receipt import → hardlink into RuntimeRoot / MO2-compatible layout

## Data model

```json
{
  "nexus": {
    "gameDomain": "skyrimspecialedition",
    "modId": 12345,
    "fileId": 67890,
    "fileName": "Example.esp",
    "version": "1.2.3",
    "sha256": "...",
    "downloadedAt": "ISO-8601"
  }
}
```

Stored under ContentStore package manifest + profile `modlist.json`.

## Module

`magiclauncher_nexus` — HTTP, auth header `apikey` / OAuth bearer, download resume, rate-limit backoff.

Credentials: DPAPI-protected in LauncherHome (`credentials/nexus.bin`), never in git.

## Legal

- User must accept Nexus ToS and MagicLauncher [LEGAL.md](../../LEGAL.md)
- Premium downloads only with user’s premium account
- Server authors must have rights to recommend Nexus files

## Acceptance

- [ ] Key validation works
- [ ] One SE mod file downloads into ContentStore with hash
- [ ] Profile can enable that mod in load order UI
- [ ] GameRoot unchanged after download
