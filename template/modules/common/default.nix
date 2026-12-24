{ lib, ... }: {
  imports = [
    ./assertions.nix
    ./sops.nix
  ];

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = lib.mkDefault true;
  };

  networking.firewall.enable = lib.mkDefault true;

  system.stateVersion = lib.mkDefault "26.11";
}
