{ ... }:

{
  flake.nixosModules.python = { pkgs, ... }: {
    environment.systemPackages = [
      # Plain python3 is enough: its built-in venv ships pip.
      pkgs.python3
    ];
  };
}
