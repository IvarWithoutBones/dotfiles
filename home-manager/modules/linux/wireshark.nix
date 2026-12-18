{ pkgs, ... }:

# System configuration for Wireshark, a network protocol analyzer.
# Used in conjunction with `modules/linux/wireshark.nix`.

{
  home.packages = [ pkgs.wireshark ];

  # Plugin to decode ISO 15118 V2G messages. Package comes from my overlay.
  home.file.".local/lib/wireshark" = {
    source = pkgs.dsv2gshark;
    recursive = true;
  };

  # Wireshark profile for dsV2Gshark.
  xdg.configFile."wireshark/profiles/dsV2Gshark" = {
    source = "${pkgs.dsv2gshark}/profiles/dsV2Gshark";
    recursive = true;
  };
}
