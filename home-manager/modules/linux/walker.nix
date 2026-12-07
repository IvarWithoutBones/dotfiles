{ ... }:

# An application launcher using GTK4.

{
  services.walker = {
    enable = true;
    enableElephantIntegration = true;
    systemd.enable = true;

    settings = {
      force_keyboard_focus = true;
      resume_last_query = true;

      providers = {
        default = [
          "desktopapplications"
          "runner"
          "calc"
          "websearch"
        ];

        prefixes = [
          {
            prefix = "#";
            provider = "1password";
          }
        ];
      };
    };
  };

  # Adds additional providers
  services.elephant = {
    enable = true;
  };
}
