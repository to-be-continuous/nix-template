#!/usr/bin/env bash
set -euo pipefail

[[ -d secrets ]] || exit 0

failed=0

while IFS= read -r -d '' file; do
  case "$(basename "$file")" in
  .gitkeep | README.md) continue ;;
  *) ;;
  esac

  if ! grep -qE '^sops:|"sops":' "$file"; then
    echo "UNENCRYPTED SECRET DETECTED: $file"
    failed=1
  fi
done < <(find secrets -type f -print0)

exit "$failed"
