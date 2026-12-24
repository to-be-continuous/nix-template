# nix-template

Template Copier générique et ultra-strict pour tout dépôt Nix / NixOS (compatible en superposition avec `template-base` sans submodule).

## Ce qu’il fournit

- **Architecture `flake-parts` modulaire** (`modules/common/`, `hosts/`, `lib/`, `tests/`).
- **`sops-nix` natif** (`.sops.yaml`, `modules/common/sops.nix`, gate anti-secret non chiffré `scripts/check-sops.sh`).
- **Tests VM KVM obligatoires** (`testers.runNixOSTest` avec tolérance zéro sur l’état systemd et le pare-feu) + tests unitaires **`nix-unit`**.
- **6 couches de *quality gates* bloquantes** via `./scripts/verify-nix.sh` (`--lint`, `--eval`, `--vm`, `--all`) :
  1. Formatage strict (`treefmt-nix` : `nixfmt` RFC 166, `shfmt`, `yamlfmt`, `taplo`).
  2. Analyse statique Nix (`statix` avec 0 règle désactivée, `deadnix --fail`, `nixf-tidy --variable-lookup`).
  3. Analyse des scripts & YAML (`shellcheck --severity=style`, `yamllint -s`, `check-jsonschema --builtin-schema gitlab-ci`, `actionlint`, `zizmor --persona=pedantic`).
  4. Secrets & SOPS (`betterleaks` + `scripts/check-sops.sh`).
  5. Évaluation zéro-warning (`abort-on-warn = true`, `config.warnings == []`, assertions de sécurité NixOS, `nix-unit`, `flake-checker`).
  6. VM KVM, build complet (`nix-fast-build`), taille de closure (`nvd` / `nix path-info`) et SBOM CycloneDX + CVE (`sbomnix` / `vulnxscan`).
- **Pipelines CI modulaires** : `.gitlab-ci.yml` + `.gitlab/ci/*.yml` et/ou `.github/workflows/*.yml` + `.github/actions/setup-nix/`.
- **Support d’un dépôt de paquets custom** (overlay consommé via input flake avec `nixpkgs.follows`).

## Utilisation avec `template-base`

```bash
# 1. Appliquer le harness générique
copier copy gh:to-be-continuous/template-base ./mon-projet \
  -d lint_command="./scripts/verify-nix.sh --lint" \
  -d test_command="./scripts/verify-nix.sh --eval"

# 2. Superposer nix-template (zéro conflit de fichiers)
copier copy gh:to-be-continuous/nix-template ./mon-projet

# 3. Initialiser Git, lockfile et hooks
cd ./mon-projet
git init && git add . && nix flake update
nix develop --command lefthook install
nix develop --command ./scripts/verify-nix.sh --all
```

## Mise à jour indépendante

```bash
copier update -a .copier-answers.yml
copier update -a .copier-answers.nix.yml
```
