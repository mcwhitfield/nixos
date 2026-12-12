{
  self,
  pkgs,
  osConfig,
  domain,
  ...
}: {
  config = self.lib.mkIf (osConfig.${domain}.workstation.enable) {
    home.packages = with pkgs; [
      ffmpegthumbnailer
      fontforge-gtk
      gnutar
      highlight
      librsvg
      jq
      mediainfo
      poppler-utils
      ranger
      transmission_4-gtk
      w3m
    ];
  };
}
