{
  description = "Jobflick local command queue";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/release-26.11";

  outputs = {self, nixpkgs}: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    jobflick = pkgs.callPackage ./nix/package.nix {src = self;};
  in {
    packages.${system}.default = jobflick;
    checks.${system}.package = jobflick;
    devShells.${system}.default = pkgs.mkShell {
      packages = with pkgs; [cargo rustc rustfmt clippy pkg-config
        libglvnd wayland libxkbcommon libx11 libxcursor libxi libxrandr libxinerama libxext];
    };
  };
}
