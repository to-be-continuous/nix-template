{
  projectRootFile = "flake.nix";

  settings.global.excludes = [
    ".copier-answers*.yml"
    "flake.lock"
    "lefthook.yml"
    "scripts/new-worktree.sh"
    "scripts/verify.sh"
    "secrets/**"
  ];

  programs = {
    nixfmt = {
      enable = true;
      strict = true;
    };

    shfmt = {
      enable = true;
      indent_size = 2;
      simplify = true;
    };

    yamlfmt = {
      enable = true;
      settings.formatter = {
        pad_line_comments = 2;
        retain_line_breaks_single = true;
      };
    };

    taplo.enable = true;
  };
}
