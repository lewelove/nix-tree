{ ... }:

{
  flake.nixosModules.web-apps =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      webApps = config.webApps;

      appType = lib.types.attrsOf (
        lib.types.submodule (
          { name, ... }: {
            options = {
              name = lib.mkOption {
                type = lib.types.str;
                default = name;
                description = "Desktop entry name";
              };

              icon = lib.mkOption {
                type = lib.types.nullOr (lib.types.either lib.types.str lib.types.path);
                default = null;
                description = "Icon name or path";
              };

              url = lib.mkOption {
                type = lib.types.str;
                description = "URL to open";
              };

              browser = lib.mkOption {
                type = lib.types.enum [
                  "chromium"
                  "firefox"
                ];
                default = "chromium";
                description = "Browser family; the module builds the launch flags";
              };

              instance = lib.mkOption {
                type = lib.types.package;
                default =
                  if config ? chromium && config.chromium.instances ? default then
                    config.chromium.instances.default.package
                  else
                    throw "webApps.${name}: set instance, the chromium default instance is not configured";
                description = "Browser instance package that opens the URL";
              };

              class = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = name;
                description = "Window class and Wayland app id; defaults to the entry key";
              };

              args = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [ ];
                description = "Extra flags appended to the browser command";
              };
            };
          }
        )
      );

      launchArgs =
        id: app:
        let
          class = if app.class == null then id else app.class;
        in
        {
          chromium =
            [ "--app=${app.url}" ]
            ++ lib.optional (class != null) "--class=${class}"
            ++ app.args;

          firefox =
            [ "--new-window" app.url ]
            ++ lib.optional (class != null) [ "--class" class ]
            ++ app.args;
        }.${app.browser};

      argv = id: app: [ (lib.getExe app.instance) ] ++ launchArgs id app;

      command =
        id: app:
        pkgs.writeShellScriptBin "${id}-web-app" ''
          set -euo pipefail

          exec ${lib.escapeShellArgs (argv id app)} "$@"
        '';
    in
    {
      options.webApps = lib.mkOption {
        type = appType;
        default = { };
        description = "Web apps, each launched by the browser instance package it names";
      };

      config = {
        hm = {
          home.packages = lib.mapAttrsToList command webApps;

          xdg.desktopEntries = lib.mapAttrs' (
            id: app:
            lib.nameValuePair id (
              {
                name = app.name;
                icon = if app.icon == null then null else toString app.icon;
                exec = "${command id app}/bin/${id}-web-app";
                terminal = false;
                categories = [
                  "Network"
                  "WebBrowser"
                ];
              }
              // lib.optionalAttrs (app.class != null) {
                settings.StartupWMClass = app.class;
              }
            )
          ) webApps;
        };
      };
    };
}
