#!/usr/bin/env bash
set -euo pipefail

export NIX_ABORT_ON_WARN=true
MODE="${1:---lint}"

run_quiet() {
  local label="$1"
  shift
  local out
  if ! out="$("$@" 2>&1)"; then
    echo "FAIL [$label]: $*"
    echo "$out"
    return 1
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
  local files=()
  if [[ -f .gitlab-ci.yml ]]; then
    files+=(.gitlab-ci.yml)
  fi
  files+=(.gitlab/ci/*.yml)
  if ((${#files[@]} > 0)); then
    check-jsonschema --builtin-schema gitlab-ci "${files[@]}"
  fi
}

run_lint() {
  local failed=0

  run_quiet "treefmt" nix fmt -- --fail-on-change || failed=1
  run_quiet "statix" statix check . || failed=1
  run_quiet "deadnix" deadnix --fail . || failed=1
  run_quiet "nixf-tidy" ./scripts/check-nixf.sh || failed=1
  run_quiet "shellcheck" run_shellcheck || failed=1
  run_quiet "yamllint" yamllint -s . || failed=1
  run_quiet "sops-check" ./scripts/check-sops.sh || failed=1
  run_quiet "secrets" betterleaks dir . --redact || failed=1

  if [[ -f .gitlab-ci.yml || -d .gitlab/ci ]]; then
    run_quiet "gitlab-ci-schema" run_gitlab_schema || failed=1
  fi

  if [[ -d .github ]]; then
    run_quiet "actionlint" actionlint || failed=1
    run_quiet "zizmor" zizmor --persona=pedantic .github || failed=1
  fi

  return "$failed"
}

run_eval() {
  run_quiet "flake-checker" flake-checker --fail-mode
  run_quiet "nix-unit" nix-unit --flake .#tests
  run_quiet "flake-eval" nix flake check --all-systems --no-build --option abort-on-warn true
}

run_vm() {
  if [[ ! -e /dev/kvm ]]; then
    echo "FAIL [vm-tests]: /dev/kvm is not available (slow software emulation is not allowed)."
    return 1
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
