{
  lib,
  stdenv,
  fetchFromGitHub,
  rustPlatform,
  cargo,
  rustc,
  lua5_5, # Must match the version used by Wireshark
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "dsv2gshark";
  version = "2.0.1";

  src = fetchFromGitHub {
    owner = "dspace-group";
    repo = "dsV2Gshark";
    rev = "v${finalAttrs.version}";
    hash = "sha256-EHlv58kKue74u5K67hPSYde/XQ0RJznr830mi6ScSME=";
  };

  cargoDeps = rustPlatform.fetchCargoVendor {
    inherit (finalAttrs)
      pname
      version
      src
      cargoRoot
      ;

    hash = "sha256-ElPNjgAtNdHQOBG3/zkWzO/TKjNwv5ki9s4qke+pBD0=";
  };

  nativeBuildInputs = [
    rustPlatform.cargoSetupHook
    rustPlatform.cargoBuildHook
    cargo
    rustc
  ];

  # For V2G_Libraries/battery-data-exchange
  cargoRoot = "V2G_Libraries/battery-data-exchange";
  buildAndTestSubdir = finalAttrs.cargoRoot;
  cargoBuildType = "release";

  makeFlags = [
    "BINARY_OUT_NAME=v2gLib.so"
    "IFLAGS_LUA=-I${lua5_5}/include"
  ];

  postPatch = ''
    # Workaround for a bug when resolving the lua runtime version
    substituteInPlace Wireshark/plugins/v2gcommon.lua \
      --replace 'local library_file' 'local library_file = library_base_file'
  '';

  preBuild = ''
    # Build v2gLib.so
    pushd V2G_Libraries/v2gLib
    make -f makefile_linux -j $NIX_BUILD_CORES ''${makeFlags[@]}
    popd
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r Wireshark/* $out
    rm -r $out/dsV2Gshark_examples

    cp -r V2G_Libraries/v2gLib/bin/* $out/plugins
    cp -r target/${stdenv.hostPlatform.rust.rustcTarget}/${finalAttrs.cargoBuildType}/libbattery_data_exchange.so $out/plugins

    runHook postInstall
  '';

  meta = {
    description = "Wireshark plugin to analyze ISO15118 V2G communication";
    homepage = "https://www.dspace.com/en/pub/home/products/special_solutions/smart-charging-solution/wireshark-charging-plug-in.cfm";
    license = lib.licenses.mit;
  };
})
