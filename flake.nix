{
  description = "Default rust flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    naersk.url = "github:nix-community/naersk";
    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, naersk, fenix }:
  let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    naerskLib = pkgs.callPackage naersk {};
    fenixLib = fenix.packages.${system};
    rustToolchain = fenixLib.stable.toolchain;
  in {
      templates.default = {
        description = "Default rust flake";
        path = ./.;
      };

      packages.${system}.default = naerskLib.buildPackage {
        src = ./.;
        cargo = rustToolchain;
        rustc = rustToolchain;
        buildInputs = [ pkgs.glib ];
        nativeBuildInputs = [ pkgs.pkg-config ];
      };

      devShells.${system}.default = pkgs.mkShell {
        buildInputs = with pkgs; [
          fenixLib.stable.cargo
          fenixLib.stable.rustc
          fenixLib.stable.rustfmt
          fenixLib.stable.clippy
          fenixLib.stable.rust-analyzer
          glib
          nushell
          cargo-mommy
        ];
        nativeBuildInputs = [ pkgs.pkg-config ];
        env.RUST_SRC_PATH = "${fenixLib.stable.rust-src}/lib/rustlib/src/rust/library";

        shellHook = ''
          exec ${pkgs.nushell}/bin/nu
        '';
      };
  };
}
