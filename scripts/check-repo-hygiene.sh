#!/usr/bin/env bash
# Fail if tracked files look like local game data, auth copies, or import quarantine.
set -euo pipefail

if ! git rev-parse --git-dir >/dev/null 2>&1; then
  echo "Not a git repository."
  exit 1
fi

mapfile -t tracked < <(git ls-files)

violations=()

matches_ext() {
  local path="$1"
  local re="$2"
  [[ "$path" =~ $re ]]
}

for path in "${tracked[@]}"; do
  base="$(basename "$path")"
  lower="${path,,}"

  # Local import quarantine
  if [[ "$lower" == samples/* ]]; then
    violations+=("$path (import quarantine belongs outside git)")
    continue
  fi

  # Runtime auth / settings copies
  case "$base" in
    auth-data-no-load|auth-data-no-load.js|skymp5-client-settings.txt|skymp_config.json)
      violations+=("$path (runtime settings/auth copy)")
      continue
      ;;
  esac

  # Env files (allow documented templates)
  if [[ "$base" == .env || "$base" == .envrc ]]; then
    violations+=("$path (local env file)")
    continue
  fi
  if [[ "$base" == .env.* && "$base" != .env.example && "$base" != .env.template ]]; then
    violations+=("$path (local env file)")
    continue
  fi

  # Path segments that should stay local
  if [[ "$lower" == *"/pluginsnoload/"* || "$lower" == *"/credentials/"* || "$lower" == *"/secrets/"* \
     || "$lower" == *"/bugreports/"* || "$lower" == *"/launcherhome/"* || "$lower" == *"/runtimeroot/"* \
     || "$lower" == *"/tools/re-pipeline/output/"* || "$lower" == *"/tools/re-pipeline/staging/"* \
     || "$lower" == *"/tools/re-pipeline/work/"* || "$lower" == *"/signing/"* ]]; then
    violations+=("$path (local-only path)")
    continue
  fi

  # Game / mod archives and keys
  if matches_ext "$lower" '\.(esp|esm|esl|bsa|ba2)$'; then
    violations+=("$path (game/mod asset)")
    continue
  fi
  if matches_ext "$lower" '\.(pem|pfx|p12|pvk|key|secret)$'; then
    violations+=("$path (key or secret material)")
    continue
  fi

  case "$base" in
    credentials.json|id_rsa|id_ed25519|id_ecdsa|.npmrc)
      violations+=("$path (credential file)")
      ;;
  esac
done

if ((${#violations[@]} > 0)); then
  echo "Repo hygiene check failed. These tracked files should stay local:"
  printf '  - %s\n' "${violations[@]}"
  exit 1
fi

echo "Repo hygiene check passed (${#tracked[@]} tracked files)."
