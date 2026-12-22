{
  description = "Toolchain for tests/visual: GTK3 + GTK4 widget screenshots";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      devShells.${system}.default = pkgs.mkShell {
        buildInputs = with pkgs; [
          gtk3
          gtk4
          pkg-config
          gcc
          sassc
          imagemagick
          xorg-server
          xdpyinfo
          xdotool
          dbus
          dejavu_fonts
          fontconfig
        ];
      };
    };
}
