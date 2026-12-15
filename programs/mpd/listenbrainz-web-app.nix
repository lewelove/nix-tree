{ ... }:

{
  flake.nixosModules.listenbrainz-web-app = { ... }: {
    webApps.listenbrainz = {
      name = "Listenbrainz";
      url = "https://listenbrainz.org";
      icon = "listenbrainz";
      browser = "chromium";
    };
  };
}
