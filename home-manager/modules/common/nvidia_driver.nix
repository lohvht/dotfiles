{ config, lib, pkgs, ... }:
let
  hasNvidiaGpu = builtins.any (gpu: gpu.driver == "nvidia") config.systemHardwareInfo.gpus;

  # readFile can't read /sys or /proc (their st_size is wrong), so take the version from the
  # host's libnvidia-ml.so.<version> instead. Needs --impure.
  hostLibDirs = builtins.filter builtins.pathExists [ /usr/lib /usr/lib64 /usr/lib/x86_64-linux-gnu ];
  hostVersions = lib.concatMap
    (dir: lib.concatMap
      (name:
        let m = builtins.match "libnvidia-ml\\.so\\.([0-9]+\\.[0-9]+(\\.[0-9]+)?)" name;
        in lib.optional (m != null) (builtins.head m))
      (builtins.attrNames (builtins.readDir dir)))
    hostLibDirs;
  isDriverInstalled = hostVersions != [ ];
  version = builtins.head hostVersions;

  driverFile = builtins.fetchurl
    "https://download.nvidia.com/XFree86/Linux-x86_64/${version}/NVIDIA-Linux-x86_64-${version}.run";
in
{
  config = lib.mkIf (pkgs.stdenv.hostPlatform.isLinux && hasNvidiaGpu) {
    assertions = [{
      assertion = isDriverInstalled;
      message = ''
        This profile lists an nvidia GPU, but no native NVIDIA driver is installed (no libnvidia-ml.so.<version> in ${lib.concatMapStringsSep ", " toString hostLibDirs}).
        Install it from your distro first (on Arch: `sudo pacman -S nvidia-open nvidia-utils`), reboot, then apply again.
      '';
    }];

    targets.genericLinux.gpu.nvidia = lib.mkIf isDriverInstalled {
      enable = true;
      inherit version;
      sha256 = builtins.convertHash {
        hash = builtins.hashFile "sha256" driverFile;
        hashAlgo = "sha256";
        toHashFormat = "sri";
      };
    };
  };
}
