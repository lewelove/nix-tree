{ ... }:

{
  flake.nixosModules.diff-to = { pkgs, ... }:
    let
      diff-to = pkgs.writers.writeFishBin "diff-to" ''
        if test (count $argv) -ne 1
          echo "Usage: diff-to <commit>"
          exit 1
        end

        ${pkgs.git}/bin/git --no-pager diff --no-color $argv[1] | ${pkgs.wl-clipboard}/bin/wl-copy
      '';
    in
    {
      environment.systemPackages = [ diff-to ];
    };
}
