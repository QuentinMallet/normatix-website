{
  # Snowfall Lib provides a customized `lib` instance with access to your flake's library
  # as well as the libraries available from your flake's inputs.
  lib, # You also have access to your flake's inputs.

  # The namespace used for your flake, defaulting to "internal" if not set.

  # All other arguments come from NixPkgs. You can use `pkgs` to pull packages or helpers
  # programmatically or you may add the named attributes as arguments here.
  pkgs,
  stdenv,
  ...
}:

stdenv.mkDerivation {
  pname = "future-blog";
  version = "0.1.0";
  src = lib.fileset.toSource {
    root = lib.snowfall.fs.get-file "/";
    fileset = lib.fileset.unions [
      (lib.snowfall.fs.get-file "/config.toml")
      (lib.snowfall.fs.get-file "/content")
      (lib.snowfall.fs.get-file "/templates")
      (lib.snowfall.fs.get-file "/sass")
      (lib.snowfall.fs.get-file "/static")
    ];
  };
  nativeBuildInputs = with pkgs; [
    zola
  ];
  buildPhase = ''
    zola build --drafts -o $out
  '';
  dontInstall = true;
}
