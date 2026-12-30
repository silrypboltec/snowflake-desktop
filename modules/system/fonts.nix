{ inputs, pkgs, ... }:
let
  jonabron = inputs.jonabron.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  fonts = {
    fontconfig = {
      enable = true;
      defaultFonts = {
        serif = [
          "Source Code Pro for Powerline"
          "Symbols Nerd Font"
        ];
        monospace = [
          "Source Code Pro for Powerline"
          "Symbols Nerd Font"
        ];
        sansSerif = [
          "Source Code Pro for Powerline"
          "Symbols Nerd Font"
        ];
        emoji = [
          "Noto Color Emoji"
        ];
      };
      localConf = ''
        <?xml version="1.0"?>
        <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
        <fontconfig>
          <alias>
            <family>Source Code Pro for Powerline</family>
            <prefer>
              <family>Symbols Nerd Font</family>
            </prefer>
          </alias>
        </fontconfig>
      '';
    };
    fontDir.enable = true;
    packages = with pkgs; [
      jonabron.gnutypewriter-font
      jonabron.cartographcf-font
      jonabron.jonafonts.synapsian
      jonabron.jonafonts.karamarea
      jonabron.jonafonts.templeos
      jonabron.jonafonts.icons
      jonabron.jonafonts.lucidabright
      jonabron.jonafonts.blexmono
      jonabron.jonafonts.w95fa
      font-awesome
      corefonts
      dejavu_fonts
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-emoji-blob-bin
      liberation_ttf
      fira-code
      fira-code-symbols
      dina-font
      proggyfonts
      uw-ttyp0
      terminus_font
      terminus_font_ttf
      tamzen
      powerline-fonts
      twitter-color-emoji
      iosevka
      nerd-fonts.symbols-only
      maple-mono.truetype
      nerd-fonts.go-mono
      tt2020
      emacs-all-the-icons-fonts
      julia-mono
      vista-fonts
    ];
  };
}
