#!/usr/bin/env bash
set -euo pipefail

MODE="${1:---lint}"

run_quiet() {
  local label="$1"
  shift
  local out
  if ! out="$("$@" 2>&1)"; then
    echo "FAIL [$label]: $*"
    echo "$out"
    exit 1
  fi
  echo "PASS [$label]"
}

run_shellcheck() {
  shopt -s globstar nullglob
  local files=(scripts/**/*.sh .githooks/*)
  if ((${#files[@]} > 0)); then
    shellcheck --severity=style "${files[@]}"
  fi
}

run_gitlab_schema() {
  shopt -s nullglob
  local files=(.gitlab-ci.yml .gitlab/ci/*.yml)
  if ((${#files[@]} > 0)); then
    check-jsonschema --builtin-schema gitlab-ci "${files[@]}"
  fi
}

run_lint() {
  run_quiet "treefmt" nix fmt -- --fail-on-change
  run_quiet "statix" statix check .
  run_quiet "deadnix" deadnix --fail .
  run_quiet "nixf-tidy" ./scripts/check-nixf.sh
  run_quiet "shellcheck" run_shellcheck
  run_quiet "yamllint" yamllint -s .
  run_quiet "sops-check" ./scripts/check-sops.sh
  run_quiet "secrets" betterleaks dir . --redact

  if [[ -f .gitlab-ci.yml || -d .gitlab/ci ]]; then
    run_quiet "gitlab-ci-schema" run_gitlab_schema
  fi

  if [[ -d .github ]]; then
    run_quiet "actionlint" actionlint
    run_quiet "zizmor" zizmor --persona=pedantic .github
  fi
}

run_eval() {
  export NIX_ABORT_ON_WARN=true
  run_quiet "flake-checker" flake-checker --fail-mode
  run_quiet "nix-unit" nix-unit --flake .#tests
  run_quiet "flake-eval" nix flake check --all-systems --no-build --option abort-on-warn true
}

run_vm() {
  export NIX_ABORT_ON_WARN=true
  if [[ ! -e /dev/kvm ]]; then
    echo "FAIL [vm-tests]: /dev/kvm absent (refus d'emulation logicielle lente)."
    exit 1
  fi
  run_quiet "vm-smoke" nix build .#checks.x86_64-linux.vm-smoke --option abort-on-warn true --print-build-logs
}

case "$MODE" in
--lint) run_lint ;;
--eval) run_eval ;;
--vm) run_vm ;;
--all)
  run_lint
  run_eval
  run_vm
  ;;
*)
  echo "Usage: $0 [--lint|--eval|--vm|--all]"
  exit 2
  ;;
esac
