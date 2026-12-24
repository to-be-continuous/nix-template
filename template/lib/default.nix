{ lib }: {
  # Return failing assertion messages for a NixOS configuration.
  failingAssertions = cfg: map (a: a.message) (lib.filter (a: !a.assertion) (cfg.assertions or [ ]));
}
