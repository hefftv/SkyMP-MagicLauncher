# Discord OAuth

## Goal

Authenticate players for SkyMP servers that use Discord via Master API / operator backends, without embedding a browser Discord login inside Skyrim when the launcher can obtain a play session first.

## Auth planes (do not conflate)

| Plane | Who | MagicLauncher role |
|-------|-----|-------------------|
| **Classic Master API** | `gateway.skymp.net` or custom `master` | Browser OAuth → poll status → play session → write PluginsNoLoad |
| **Operator backend** (Alduinak-style) | `API_URL/users/login-discord` | Same pattern against operator host |
| **Directory-managed** (Frostfall) | Directory `/api/auth/discord/*` + `play-grants` | Ticket → `session` in PluginsNoLoad |
| **Offline** | No Discord | `gameData.profileId` only |

Profile must declare `auth.plane`: `master-api` | `operator` | `directory` | `offline`.

## UX flow (master-api / operator)

```
User clicks Sign in with Discord
  → open system browser to {master}/api/users/login-discord?state=...
  → launcher polls {master}/api/users/login-discord/status?state=...
  → receive token / Discord identity
  → POST/play route → session ticket
  → write Data/Platform/PluginsNoLoad/auth-data-no-load.js
       as: //{"session":"<ticket>", ...optional fields}
  → write skymp5-client-settings.txt (ip/port/master/key) without secrets when possible
```

Reference: Alduinak README auth path; Frostfall `play-grants` → PluginsNoLoad.

## Security requirements

- Use cryptographically random `state` (CSRF)
- Prefer loopback redirect or official status-poll pattern (no custom URL scheme unless registered)
- Store tokens with OS DPAPI / Windows Credential Manager — never plain text in profile.json
- Isolate auth blob **per ServerProfile** (no cross-server session bleed)
- Clear auth when profile deactivated or user signs out
- Redact tokens from logs and RE pipeline output
- Do not scrape Discord credentials; OAuth only

## Implementation sketch (C++)

| Module | Responsibility |
|--------|----------------|
| `magiclauncher_auth` | State machine, HTTP client, token store |
| `AuthProvider` interface | `MasterApiAuth`, `OperatorAuth`, `DirectoryAuth`, `OfflineAuth` |
| UI | “Sign in”, status, account display name, sign out |

Dependencies: HTTPS client (WinHTTP / libcurl via vcpkg), JSON (nlohmann).

## Config (profile / app)

```json
"auth": {
  "plane": "master-api",
  "masterUrl": "https://gateway.skymp.net",
  "clientIdHint": null,
  "scopes": [],
  "pollIntervalMs": 1500,
  "pollTimeoutMs": 180000
}
```

App-level Discord Application registration (if we host our own OAuth app) documented in CONTRIBUTING — many servers use **their** master, so MagicLauncher is often a **generic OAuth client** driven by profile URLs, not a single Discord app.

## Acceptance

- [ ] Offline profile launches without Discord
- [ ] Master-api profile can complete browser login and write PluginsNoLoad
- [ ] Switching profiles does not reuse previous session file
- [ ] Cancelled login leaves no partial secrets on disk
