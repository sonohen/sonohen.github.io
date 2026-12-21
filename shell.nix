{ pkgs ? import <nixpkgs> {} }:

pkgs.mkShellNoCC {
  packages = [
    pkgs.hugo
    pkgs.dart-sass
    pkgs.git
    pkgs.gnumake
  ];
}
