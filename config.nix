# This file should be at ~/.config/nixpkgs/config.nix
# https://nix-community.github.io/home-manager/options.html#opt-nixpkgs.config
{
  # Allow installation of non-free pkgs
  allowUnfree = true;
  nvidia.acceptLicense = true;
}
