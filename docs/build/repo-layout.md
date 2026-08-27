# Intended repository layout

```text
SkyMP-MagicLauncher/
  README.md
  LICENSE                 # TODO choose (MIT recommended for launcher-only code)
  CMakeLists.txt
  CMakePresets.json
  vcpkg.json
  .gitignore
  schemas/
    server-profile.schema.json
  docs/                   # you are here
  installer/
    MagicLauncher.iss
    assets/
  src/
    app/                  # UI + main()
    core/
    gameroot/
    store/
    overlay/
    runtime/
    settings/
    launch/
    import/
  tools/
    re-pipeline/          # PowerShell stages (Phase 4)
  tests/
  samples/                # gitignored — owned launcher packages
```

## CMake targets (planned)

- `magiclauncher` → `magiclauncher.exe`  
- `magiclauncher_core` (static lib linking all core modules)  
- `magiclauncher_tests`  

## Installer payload

Inno reads from `${CMAKE_BINARY_DIR}/Release` (or `installer/payload` staged by CI).
