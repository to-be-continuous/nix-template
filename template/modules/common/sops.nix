{ lib, ... }: {
  # Baseline sops-nix settings.
  # Store all encrypted secrets under `secrets/*.sops.yaml` and wire
  # `sops.defaultSopsFile` + `sops.secrets.<name>` in each host or module.
  sops = {
    age.sshKeyPaths = lib.mkDefault [ "/etc/ssh/ssh_host_ed25519_key" ];
    validateSopsFiles = lib.mkDefault true;
  };
}
