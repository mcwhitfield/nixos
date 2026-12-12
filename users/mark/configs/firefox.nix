{
  self,
  pkgs,
  domain,
  config,
  osConfig,
  ...
}: let
  inherit (self.lib) mkIf;
  inherit (config.lib.file) mkOutOfStoreSymlink;
  # extensions = with pkgs.nur.repos.rycee.firefox-addons; {
  # "{446900e4-71c2-419f-a6a7-df9c091e268b}" = bitwarden;
  # "{74145f27-f039-47ce-a470-a662b129930a}" = clearurls;
  # "addon@darkreader.org" = darkreader;
  # "jid1-BoFifL9Vbdl2zQ@jetpack" = decentraleyes;
  # "jid1-MnnxcxisBPnSXQ@jetpack" = privacy-badger;
  # "uBlock0@raymondhill.net" = ublock-origin;
  #  "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = vimium;
  # };
  configDir = "${config.home.homeDirectory}/.mozilla";
in {
  config = mkIf (osConfig.${domain}.workstation.enable) {
    home.persistDirs = [
      configDir
      "${config.xdg.configHome}/tor project"
    ];
    home.packages = [pkgs.tor-browser];
    xdg.configFile."mozilla".source = mkOutOfStoreSymlink configDir;
    programs.firefox = {
      enable = true;
      package = pkgs.firefox.override {
        cfg.smartcardSupport = true;
      };
      configPath = ".mozilla/firefox";
      policies = {
        AppAutoUpdate = false;
        DisableSetDesktopBackground = true;
        DisplayBookmarksToolbar = true;
        DontCheckDefaultBrowser = true;
        EnableTrackingProtection = {
          Value = true;
          Cryptomining = true;
          Fingerprinting = true;
        };
        HardwareAcceleration = true;
        Homepage = {
          Locked = true;
          StartPage = "previous-session";
        };
        NetworkPrediction = true;
        OfferToSaveLogins = false;
      };
      profiles.mark = {
        bookmarks = {
          force = true;
          settings = [
            {
              name = "GMail";
              keyword = "m";
              url = "https://mail.google.com";
            }
          ];
        };

        id = 0;

        name = "Mark Whitfield";

        # extensions = builtins.attrValues extensions;

        search = {
          default = "ddg";
          force = true;
          engines = {
            bing.metaData.hidden = true;
            ebay.metaData.hidden = true;
            google.metaData.alias = "g";
            wikipedia.metaData.alias = "wiki";

            Gmail = {
              urls = [{template = "https://mail.google.com/#search/{searchTerms}";}];
              definedAliases = ["m"];
            };
          };
        };

        settings = {
          "gfx.webrender.all" = true;
          "media.ffmpeg.vaapi.enabled" = true;
          "reader.parse-on-load.force-enabled" = true;
          "security.webauthn.webauthn" = true;
          "security.webauthn.webauthn_enable_usbtoken" = true;
          "widget.dmabuf.force-enabled" = true;
        };
      };
    };
  };
}
