{
  pkgs,
  lib,
  config,
  ...
}:
{
  # https://github.com/applicative-systems/vzvm
  nix.linux-builder = {
    enable = true;
    # FIXME upstream fix or prepare alternative. If the wrong (base: lix, nix in script is used, adding the ssh-key of the guest hangs)
    package = pkgs.darwin.linux-builder-vz.override {
      modules = [
        {
          virtualisation.host.pkgs = lib.mkForce (
            pkgs.extend (
              _: _: {
                nix = config.nix.package;
              }
            )
          );
        }
      ];
    };

    # Required for Rosetta. Without x86_64-linux the builder never advertises it,
    # and Rosetta — the entire point of this backend — goes unused.
    systems = [
      "aarch64-linux"
      "x86_64-linux"
    ];

    # allow running nixos integration tests
    config.virtualisation.vz.nestedVirtualization = true;
    supportedFeatures = [
      "kvm"
      "benchmark"
      "big-parallel"
      "nixos-test"
    ];

  };

}
