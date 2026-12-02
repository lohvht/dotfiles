# Your overlays go here (see https://nixos.wiki/wiki/Overlays)
final: prev:
let
in
{
  # # Example temporarily overriding of values:
  # # https://github.com/NixOS/nixpkgs/blob/d74af49cac8949105ce8e43abf23f403bcaf712b/pkgs/by-name/ma/makemkv/package.nix#L45
  # # In this case, we need to override the 
  # makemkv = prev.makemkv.overrideAttrs (old: {
  #   passthru = old.passthru // {
  #     srcs = old.passthru.srcs // {
  #       bin = ./makemkv-bin-2.0.0.tar.gz;
  #       oss = ./makemkv-oss-2.0.0.tar.gz;
  #     };
  #   };
  # });

  # NOTE: Actual overlays don't really care about
  # The line below adds our custom packages into the overlay.
} // import ../pkgs { pkgs = final; }
