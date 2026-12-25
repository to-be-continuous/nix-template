# nix-template

Generic, strict Copier template for Nix and NixOS repositories. It overlays cleanly on top of `template-base` with no Git submodules.

## What It Includes

- **Modular `flake-parts` architecture**: `modules/common/`, `hosts/`, `lib/`, and `tests/`.
- **Native `sops-nix` support**: `.sops.yaml`, `modules/common/sops.nix`, and `scripts/check-sops.sh` to block unencrypted secrets.
- **Mandatory KVM VM tests**: `testers.runNixOSTest` with zero tolerance for failed systemd units or firewall errors, plus **`nix-unit`** unit tests.
- **Six blocking quality-gate layers** through `./scripts/verify-nix.sh` (`--lint`, `--eval`, `--vm`, `--all`):
  1. Strict formatting (`treefmt-nix`: `nixfmt` RFC 166, `shfmt`, `yamlfmt`, `taplo`).
  2. Static Nix analysis (`statix` with zero disabled rules, `deadnix --fail`, `nixf-tidy --variable-lookup`).
  3. Script and YAML analysis (`shellcheck --severity=style`, `yamllint -s`, `check-jsonschema --builtin-schema gitlab-ci`, `actionlint`, `zizmor --persona=pedantic`).
  4. Secrets and SOPS (`betterleaks` and `scripts/check-sops.sh`).
  5. Zero-warning evaluation (`abort-on-warn = true`, `config.warnings == []`, NixOS security assertions, `nix-unit`, `flake-checker`).
  6. KVM VM tests, full build (`nix-fast-build`), closure size (`nvd` / `nix path-info`), and CycloneDX SBOM + CVE scans (`sbomnix` / `vulnxscan`).
- **Modular CI pipelines**: `.gitlab-ci.yml` with `.gitlab/ci/*.yml`, `.github/workflows/*.yml` with `.github/actions/setup-nix/`, or both.
- **Custom packages repository support**: consumes an overlay through a flake input with `nixpkgs.follows`.

## Use with `template-base`

```bash
# 1. Apply the base harness
copier copy gh:to-be-continuous/template-base ./my-project \
  -d lint_command="./scripts/verify-nix.sh --lint" \
  -d test_command="./scripts/verify-nix.sh --eval"

# 2. Overlay nix-template (zero file conflicts)
copier copy gh:to-be-continuous/nix-template ./my-project

# 3. Initialize Git, lockfile, and hooks
cd ./my-project
git init && git add . && nix flake update
nix develop --command lefthook install
nix develop --command ./scripts/verify-nix.sh --all
```

## Independent Updates

```bash
copier update -a .copier-answers.yml
copier update -a .copier-answers.nix.yml
```
