{lib, rustPlatform, pkg-config, makeWrapper, libglvnd, wayland, libxkbcommon,
  libx11, libxcursor, libxi, libxrandr, libxinerama, libxext, fetchFromGitHub, src}: let
  execariumSrc = fetchFromGitHub {
    owner = "sguzman";
    repo = "execarium";
    rev = "7fcefb2a2382670596227249d3524dff2d0df9aa";
    hash = "sha256-3/5fNGv3A3ENn/OtBojco5rTGWtishZFbVSRzuLP5xs=";
  };
  manifest = builtins.fromTOML (builtins.readFile ../Cargo.toml);
  graphics = [libglvnd wayland libxkbcommon libx11 libxcursor libxi libxrandr libxinerama libxext];
in
  rustPlatform.buildRustPackage {
    pname = manifest.package.name;
    version = manifest.package.version;
    inherit src;
    cargoLock.lockFile = ./Cargo.lock;
    postPatch = ''
      cp ${./Cargo.lock} Cargo.lock
      substituteInPlace Cargo.toml \
        --replace-fail 'execarium = { git = "https://github.com/sguzman/execarium", rev = "7fcefb2a2382670596227249d3524dff2d0df9aa" }' \
        'execarium = { path = "${execariumSrc}" }'
    '';
    nativeBuildInputs = [pkg-config makeWrapper];
    buildInputs = graphics;
    postFixup = ''
      wrapProgram "$out/bin/jobflick" \
        --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath graphics}"
    '';
    doCheck = true;
  }
