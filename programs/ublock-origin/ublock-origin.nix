{ ... }:

{
  # One module for both browsers. Everything up to the browser switch turns
  # `settings` into the managed settings object, so Chromium and Firefox get
  # the same filter text and the same admin settings from the same code.
  flake.lib.ublockOrigin =
    {
      pkgs,
      lib,
      browser,
      settings ? import ./_settings.nix,
    }:
    let
      version = "1.75.0";

      addonId = "uBlock0@raymondhill.net";

      banner = "! Managed by Nix: edits in this pane are overwritten on next start";

      userFilters = settings.userFilters or { };

      userFiltersOk = builtins.isAttrs userFilters;

      sites = if userFiltersOk then userFilters.sites or { } else { };

      raw = if userFiltersOk then userFilters.raw or null else null;

      trimTrailingEmpty =
        lines:
        if lines == [ ] then
          [ ]
        else if lib.last lines == "" then
          trimTrailingEmpty (lib.init lines)
        else
          lines;

      rawTypeOk = raw == null || builtins.isPath raw || builtins.isString raw;

      rawLines =
        if rawTypeOk && raw != null then
          trimTrailingEmpty (lib.splitString "\n" (if builtins.isPath raw then builtins.readFile raw else raw))
        else
          [ ];

      groups = lib.filter (group: group != [ ]) (
        lib.mapAttrsToList (site: rules: map (rule: site + rule) rules) sites
      );

      section =
        header: lines:
        lib.optionals (lines != [ ]) ([ header "" ] ++ lines);

      sections = [
        (section "!! userFilters.sites" (lib.concatLists (lib.intersperse [ "" ] groups)))
        (section "!! userFilters.raw" rawLines)
      ];

      filterLines =
        [ banner ]
        ++ lib.optionals (sections != [ ]) ([ "" ] ++ lib.concatLists (lib.intersperse [ "" ] sections));

      badRule = rule: !(builtins.isString rule) || !(lib.hasPrefix "#" rule) || lib.hasInfix "\n" rule;

      badKey = key: builtins.match "[^[:space:]]+" key == null;

      problems =
        lib.optionals (!userFiltersOk) [
          "userFilters must be an attrset with sites or raw; a string or a list of lines is no longer accepted"
        ]
        ++ lib.optionals (!rawTypeOk) [
          "userFilters.raw must be a string or a path: ${builtins.toJSON raw}"
        ]
        ++ map (key: "site name must not be empty and must not contain spaces: ${builtins.toJSON key}") (
          lib.filter badKey (lib.attrNames sites)
        )
        ++ lib.concatLists (
          lib.mapAttrsToList (
            site: rules:
            map (rule: "site ${site}: rule must start with \"#\" and must fit on one line: ${builtins.toJSON rule}") (
              lib.filter badRule rules
            )
          ) sites
        );

      adminSettingsPolicy = lib.optionalAttrs (settings ? adminSettings) {
        adminSettings = builtins.toJSON settings.adminSettings;
      };

      toOverwrite =
        lib.optionalAttrs (settings ? filterLists) {
          inherit (settings) filterLists;
        }
        // lib.optionalAttrs (settings ? userFilters) {
          filters = filterLines;
        };

      managedSettings = adminSettingsPolicy // lib.optionalAttrs (toOverwrite != { }) {
        inherit toOverwrite;
      };

      filters = if settings ? userFilters then filterLines else null;

      chromiumExtension = pkgs.stdenv.mkDerivation {
        pname = "ublock-origin";
        inherit version;

        src = pkgs.fetchurl {
          url = "https://github.com/gorhill/uBlock/releases/download/${version}/uBlock0_${version}.chromium.zip";
          hash = "sha256-OTz5VwnRB01AIpcOkBTkNDlcU6giOH8eJfQ76Xz0tYI=";
        };

        nativeBuildInputs = [ pkgs.unzip ];
        unpackPhase = "unzip $src -d .";

        installPhase = ''
          runHook preInstall

          mkdir -p $out
          cp -r uBlock0.chromium/* $out/

          substituteInPlace $out/js/vapi-background.js \
            --replace-fail \
              "bin = await vAPI.storage.get('cachedManagedStorage') || {};" \
              "bin = {};"

          runHook postInstall
        '';
      };

      chromiumExtensionId =
        let
          hex = builtins.substring 0 32 (builtins.hashString "sha256" "${chromiumExtension}");

          hexDigit =
            c:
            builtins.head (
              builtins.filter (i: builtins.substring i 1 "0123456789abcdef" == c) (builtins.genList (i: i) 16)
            );
        in
        builtins.concatStringsSep "" (
          builtins.genList (
            i: builtins.substring (hexDigit (builtins.substring i 1 hex)) 1 "abcdefghijklmnop"
          ) 32
        );

      chromiumPolicy = {
        "3rdparty".extensions.${chromiumExtensionId} = managedSettings;
      };

      firefoxExtensionPath = "share/mozilla/extensions/{ec8030f7-c20a-464f-9b0e-13a3a9e97384}";

      firefoxExtension = pkgs.stdenvNoCC.mkDerivation {
        pname = "ublock-origin";
        inherit version;

        src = pkgs.fetchurl {
          url = "https://github.com/gorhill/uBlock/releases/download/${version}/uBlock0_${version}.firefox.signed.xpi";
          hash = "sha256-W3RBWGBFY3BkS9gPFhJehlsObDVrtd/PuEBpln6qUoc=";
        };

        dontUnpack = true;

        installPhase = ''
          install -Dm644 "$src" $out/${firefoxExtensionPath}/${addonId}.xpi
        '';
      };

      firefoxPolicy = {
        ExtensionSettings.${addonId} = {
          installation_mode = "force_installed";
          install_url = "file://${firefoxExtension}/${firefoxExtensionPath}/${addonId}.xpi";
        };

        "3rdparty".Extensions.${addonId} = managedSettings;
      };

      # Same record shape the Chromium flake already takes: name, version,
      # extension, id, policy, filters.
      record =
        if browser == "chromium" then
          {
            extension = chromiumExtension;
            id = chromiumExtensionId;
            policy = chromiumPolicy;
          }
        else if browser == "firefox" then
          {
            extension = firefoxExtension;
            id = addonId;
            policy = firefoxPolicy;
          }
        else
          throw "ublock-origin: browser must be \"chromium\" or \"firefox\": ${builtins.toJSON browser}";
    in
    if problems != [ ] then
      throw "ublock-origin: invalid settings:\n  - ${lib.concatStringsSep "\n  - " problems}"
    else
      {
        name = "ublock-origin";
        inherit version filters;
      }
      // record;
}
