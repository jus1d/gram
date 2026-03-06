{
  mkShell,
  makeFontsConf,
  pkgsCross,

  gram-editor,

  rust-analyzer,
  rustup,
  cargo-nextest,
  cargo-hakari,
  cargo-machete,
  cargo-zigbuild,
  nixfmt-rfc-style,
  protobuf,
  nodejs_22,
  zig,
}:
(mkShell.override { inherit (gram-editor) stdenv; }) {
  inputsFrom = [ gram-editor ];
  packages = [
    rust-analyzer
    rustup
    cargo-nextest
    cargo-hakari
    cargo-machete
    cargo-zigbuild
    nixfmt-rfc-style
    # TODO: package protobuf-language-server for editing gram.proto
    # TODO: add other tools used in our scripts

    # `build.nix` adds this to the `gram-editor` wrapper (see `postFixup`)
    # we'll just put it on `$PATH`:
    nodejs_22
    zig
  ];

  env =
    let
      baseEnvs =
        (gram-editor.overrideAttrs (attrs: {
          passthru = { inherit (attrs) env; };
        })).env; # exfil `env`; it's not in drvAttrs
    in
    (removeAttrs baseEnvs [
      "LK_CUSTOM_WEBRTC" # download the staticlib during the build as usual
      "GRAM_UPDATE_EXPLANATION" # allow auto-updates
      "CARGO_PROFILE" # let you specify the profile
      "TARGET_DIR"
    ])
    // {
      # note: different than `$FONTCONFIG_FILE` in `build.nix` – this refers to relative paths
      # outside the nix store instead of to `$src`
      FONTCONFIG_FILE = makeFontsConf {
        fontDirectories = [
          "./assets/fonts/myna"
          "./assets/fonts/fira-sans"
        ];
      };
      PROTOC = "${protobuf}/bin/protoc";
      GRAM_ZSTD_MUSL_LIB = "${pkgsCross.musl64.pkgsStatic.zstd.out}/lib";
    };
}
