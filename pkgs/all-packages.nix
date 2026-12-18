final: prev:

let
  pkgs = final;
in
with pkgs;
{
  apotris = prev.apotris.overrideAttrs (oldAttrs: {
    version = "4.1.1b";

    # Adds support for shaders in $XDG_DATA_HOME. Should be removed when 4.1.1+ is released.
    src = fetchFromGitea {
      domain = "gitea.com";
      owner = "akouzoukos";
      repo = "apotris";
      rev = "225fe63affe8e5b33d038c48acb151b0b342c060";
      hash = "sha256-QxXhHoXXKZ4ql/EHqqmn1vYfM/PYSR49PZ/9R+952xc=";
      fetchSubmodules = true;
    };

    nativeBuildInputs = oldAttrs.nativeBuildInputs or [ ] ++ [ makeWrapper ];

    postInstall = ''
      # Required for the audio/shaders to be found
      wrapProgram $out/bin/Apotris --chdir "$out"
    '';
  });

  cat-command = callPackage ./cat-command { };

  copy = callPackage ./copy { };

  cd-file = callPackage ./cd-file { };

  copy-nix-derivation = callPackage ./copy-nix-derivation { };

  createScript = callPackage ./createScript { };

  discord-with-openasar = callPackage ./discord-with-openasar { };

  dotfiles-tool = callPackage ./dotfiles-tool { };

  dmenu-configured = callPackage ./dmenu-configured { };

  dsv2gshark = callPackage ./dsv2gshark { };

  git-add-fuzzy = callPackage ./git-add-fuzzy { };

  git-checkout-fuzzy = callPackage ./git-checkout-fuzzy { };

  git-submodule-reset = callPackage ./git-submodule-reset { };

  iterm2-shell-integration = callPackage ./iterm2-shell-integration { };

  language-server-bitbake = callPackage ./language-server-bitbake { };

  livesplit-one = callPackage ./livesplit-one { };

  loenn = callPackage ./loenn { };

  mkscript = callPackage ./mkscript { };

  nix-search-fzf = callPackage ./nix-search-fzf { };

  picoscope = callPackage ./picoscope {
    oldPicoscope = prev.picoscope;
  };

  probe-rs-udev-rules = callPackage ./probe-rs-udev-rules { };

  proton-ge-runner = callPackage ./proton-ge-runner { };

  qutebrowser-scripts = lib.recurseIntoAttrs (callPackage ./qutebrowser/scripts { });

  read-macos-alias = callPackage ./read-macos-alias { };

  symphony-recomp = callPackage ./symphony-recomp { };

  sway-unwrapped = prev.sway-unwrapped.overrideAttrs (oldAttrs: {
    patches = oldAttrs.patches or [ ] ++ [
      (pkgs.fetchurl {
        # Add support for dbus menus in tray icons, which makes it possible for them to be interactive.
        # This patch comes from the following PR: https://github.com/swaywm/sway/pull/8920
        url = "https://github.com/swaywm/sway/compare/5bc72dee4771a2d2d2648b8f69d30e0747f263f6...d18bf0f2610ecc745d7c8c78977227b59f472e31.patch";
        hash = "sha256-FW+RER/MmKZ9Gd+ei3aHA0BeKHGdLQm48A4XAyCkPFE=";
      })
    ];
  });

  transcode-video = callPackage ./transcode-video { };

  yabai-zsh-completions = callPackage ./yabai-zsh-completions { };
}
