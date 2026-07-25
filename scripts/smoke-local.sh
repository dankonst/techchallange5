#!/bin/sh
set -eu

project_root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
script_path="$project_root/scripts/smoke-local.ps1"

if command -v pwsh >/dev/null 2>&1; then
  exec pwsh -NoProfile -File "$script_path"
fi

if command -v powershell.exe >/dev/null 2>&1; then
  if command -v cygpath >/dev/null 2>&1; then
    script_path="$(cygpath -w "$script_path")"
  fi
  exec powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$script_path"
fi

echo "PowerShell não encontrado; execute os smoke tests em um host com PowerShell." >&2
exit 1
