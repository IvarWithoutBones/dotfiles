{ pkgs, ... }:

# Language dictionaries/locales.

{
  environment.systemPackages = with pkgs; [
    # Used by QT/GTK applications for spell checking.
    hunspell
    hunspellDicts.en_US
    hunspellDicts.nl_NL

    # Used by some applications (e.g. Emacs) for spell checking.
    (aspellWithDicts (
      dicts: with dicts; [
        en
        nl
      ]
    ))
  ];

  # Locales
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocales = [ "nl_NL.UTF-8/UTF-8" ];

    # Use Dutch locale settings for things like measurements.
    extraLocaleSettings = {
      LC_ADDRESS = "nl_NL.UTF-8";
      LC_IDENTIFICATION = "nl_NL.UTF-8";
      LC_MEASUREMENT = "nl_NL.UTF-8";
      LC_MONETARY = "nl_NL.UTF-8";
      LC_NAME = "nl_NL.UTF-8";
      LC_NUMERIC = "nl_NL.UTF-8";
      LC_PAPER = "nl_NL.UTF-8";
      LC_TELEPHONE = "nl_NL.UTF-8";
    };
  };
}
