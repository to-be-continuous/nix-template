{ config, lib, ... }: {
  assertions = [
    {
      assertion = config.warnings == [ ];
      message = ''
        Zero-warning policy violated. Fix all NixOS warnings:
        ${lib.concatStringsSep "\n- " config.warnings}
      '';
    }
    {
      assertion = config.networking.firewall.enable;
      message = "Firewall must remain enabled by baseline security assertions.";
    }
    {
      assertion = !lib.any (u: (u.password or null) != null) (lib.attrValues config.users.users);
      message = "Plaintext user password detected in users.users.*.password. Use sops-nix hashedPasswordFile.";
    }
    {
      assertion =
        !(
          config.services.openssh.enable
          && (config.services.openssh.settings.PermitRootLogin or "no") == "yes"
        );
      message = "SSH PermitRootLogin = 'yes' is forbidden by baseline security assertions.";
    }
  ];
}
