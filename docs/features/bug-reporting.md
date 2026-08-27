# In-app bug report form

## Goal

Let users send structured bug reports with **redacted** diagnostics (receipts, logs) — optionally open a GitHub issue or save a local bundle.

## Fields (match GitHub template)

| Field | Required | Notes |
|-------|----------|-------|
| Title | yes | Short summary |
| What happened | yes | |
| Expected | yes | |
| Steps to reproduce | yes | |
| MagicLauncher version | auto | `MAGICLAUNCHER_VERSION` |
| OS | auto | Windows build |
| Game edition | yes | SE / AE |
| Game build hint | optional | e.g. 1.6.1170 |
| Profile id | optional | slug only |
| Auth plane | optional | offline / master / directory |
| Load-order mode | optional | server / manual / auto |
| Attach LaunchReceipt | optional | **redacted** |
| Attach last log | optional | strip tokens |
| Consent | yes | Agree to LEGAL + data included |

## Redaction rules

Before attach/upload:

- Strip `session`, Bearer tokens, Nexus API keys, Discord tokens  
- Replace absolute paths with `{GameRoot}`, `{RuntimeRoot}`, `{LauncherHome}`  
- Never include ContentStore blob bytes  

## Actions

1. **Save bundle** → `%LocalAppData%\SkyMP-MagicLauncher\bugreports\<timestamp>.zip`  
2. **Open GitHub** → prefilled issue URL or `gh issue create` when configured  
3. **Copy markdown** → clipboard for Discord support channels  

## Module

`magiclauncher_support` — form UI, redaction, zip, optional GitHub deep link.

Repo template: [`.github/ISSUE_TEMPLATE/bug_report.yml`](../../.github/ISSUE_TEMPLATE/bug_report.yml)
