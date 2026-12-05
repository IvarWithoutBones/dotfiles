{
  lib,
  stdenv,
  fetchzip,
  fetchurl,
  makeShellWrapper,
  wrapGAppsHook3, # For the file dialog
  makeDesktopItem,
  copyDesktopItems,
  autoPatchelfHook,
  dotnetCorePackages,
  glfw,
  openal,
  SDL2,
  nativefiledialog-extended,
  icoutils,
}:

let
  runtimeDir = "\${XDG_DATA_HOME:-~/.local/share}/SymphonyRecomp";

  icon = fetchurl {
    url = "https://raw.githubusercontent.com/BlackLabelHQ/SymphonyRecomp/refs/tags/v1.3.0p/assets/icon/SymphonyRecomp.ico";
    hash = "sha256-wXPvOq8Z+N087wJ41ExPvY87w12Ho2VdbbAIKRMJMYQ=";
  };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "SymphonyRecomp";
  version = "1.3.0p";

  src = fetchzip {
    url = "https://github.com/BlackLabelHQ/SymphonyRecomp/releases/download/v${finalAttrs.version}/SymphonyRecomp-v${finalAttrs.version}-linux-x64.tar.gz";
    hash = "sha256-kaGZjr0GjnEYcqvos2rkYAO+s2/p7DZLgpD11/xS/4U=";
    stripRoot = false;
  };

  desktopItems = [
    (makeDesktopItem {
      name = "symphonyrecomp";
      desktopName = "SymphonyRecomp";
      comment = finalAttrs.meta.description;
      exec = "sotn";
      icon = "symphonyrecomp";
      categories = [ "Game" ];
      keywords = [
        "Castlevania"
        "Symphony of the Night"
        "Recompilation"
      ];
    })
  ];

  nativeBuildInputs = [
    makeShellWrapper
    wrapGAppsHook3
    autoPatchelfHook
    copyDesktopItems
    icoutils
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    SDL2
    glfw
    openal
    nativefiledialog-extended
  ];

  dontConfigure = true;
  dontStrip = true;
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,libexec}
    cp -r * $out/libexec

    # Replace vendored libraries with versions from nixpkgs
    for lib in libglfw.so.3 libSDL2-2.0.so libopenal.so nfd.so; do
      rm $out/libexec/$lib
      patchelf $out/libexec/sotn --add-needed $lib
    done
    patchelf $out/libexec/sotn --replace-needed nfd.so libnfd.so # Named differently in nixpkgs

    # Logs and configuration files are stored in the working directory, which would clutter the home directory.
    # This instead puts it in $XDG_DATA_HOME/SymphonyRecomp, together with bundled mods.
    rm $out/libexec/run.sh
    makeShellWrapper $out/libexec/sotn $out/bin/sotn \
      --run '! test -d "${runtimeDir}" && mkdir -p "${runtimeDir}" && cp -r "${placeholder "out"}/libexec/mods" "${runtimeDir}" && chmod -R u+w "${runtimeDir}/mods"' \
      --run 'cd "${runtimeDir}"' \
      --set DOTNET_ROOT ${dotnetCorePackages.runtime_10_0}/share/dotnet \
      ''${gappsWrapperArgs[@]}

    # Install the icons
    icotool --extract --icon ${icon} --output $TMPDIR
    for f in $TMPDIR/*SymphonyRecomp_*.png; do
      resolution=$(basename $f | cut -d _ -f 3 | cut -d x -f 1,2) # SymphonyRecomp_1_256x256x32.png -> 256x256
      install -Dm644 $f $out/share/icons/hicolor/$resolution/apps/symphonyrecomp.png
    done

    runHook postInstall
  '';

  meta = {
    description = "Recompilation project for Castlevania: Symphony of the Night for the PSX";
    homepage = "https://github.com/BlackLabelHQ/SymphonyRecomp";
    changelog = "https://github.com/BlackLabelHQ/SymphonyRecomp/blob/v${finalAttrs.version}/CHANGELOG.md";
    mainProgram = "sotn";
    sourceProvenance = [ lib.sourceTypes.binaryBytecode ];
    platforms = lib.intersectLists lib.platforms.linux lib.platforms.x86_64;
    license = lib.licenses.unfree; # The license is not specified upstream. Note that the user has to bring their own assets.
  };
})
