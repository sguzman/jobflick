{lib, rustPlatform, pkg-config, makeWrapper, libglvnd, wayland, libxkbcommon,
  libx11, libxcursor, libxi, libxrandr, libxinerama, libxext, src}: let
  manifest = builtins.fromTOML (builtins.readFile ../Cargo.toml);
  graphics = [libglvnd wayland libxkbcommon libx11 libxcursor libxi libxrandr libxinerama libxext];
in
  rustPlatform.buildRustPackage {
    pname = manifest.package.name;
    version = manifest.package.version;
    inherit src;
    cargoLock = {
      lockFile = ../Cargo.lock;
      # Cargo.lock pins the Git dependency to a full commit.
      allowBuiltinFetchGit = true;
    };
    nativeBuildInputs = [pkg-config makeWrapper];
    buildInputs = graphics;
    postFixup = ''
      wrapProgram "$out/bin/jobflick" \
        --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath graphics}"
    '';
    doCheck = true;
  }
