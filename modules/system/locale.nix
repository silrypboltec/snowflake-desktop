{ pkgs, ... }:
{
  time.timeZone = "Europe/Berlin";
  console.keyMap = "colemak";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = builtins.listToAttrs (
    map
      (n: {
        name = "LC_${n}";
        value = "de_DE.UTF-8";
      })
      [
        "ADDRESS"
        "IDENTIFICATION"
        "MEASUREMENT"
        "MONETARY"
        "NAME"
        "NUMERIC"
        "PAPER"
        "TELEPHONE"
        "TIME"
      ]
  );
  i18n.inputMethod = {
    enable = true;
    type = "ibus";
    ibus.engines = with pkgs.ibus-engines; [
      uniemoji
      typing-booster
      m17n
    ];
  };
  environment.variables.IBUS_COMPONENT_PATH = "/run/current-system/sw/share/ibus/component";
}
