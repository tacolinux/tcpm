{ pkgs ? import <nixpkgs> {} }:
// development shell for nixos.
pkgs.mkShell {
  packages = with pkgs; [
    nim
    nimble
    pkg-config
    libarchive
    openssl
  ];
}