{ config, lib, options, pkgs, ... }:
let
  vscodeArgvParamsDefaults = {
    # # Use software rendering instead of hardware accelerated rendering.
    # # This can help in cases where you see rendering issues in VS Code.
    # "disable-hardware-acceleration"= true;

    # Allows to disable crash reporting.
    # Should restart the app if the value is changed.
    "enable-crash-reporter"= false;
    # Unique id used for correlating crash reports sent from this instance.
    # Do not edit this value.
    "enable-proposed-api" = [
        "jeanp413.open-remote-ssh"
    ];
  };
in
{
  options.linuxInfo = {
    distro = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ "arch" "ubuntu" ]);
      # TODO: only support arch for now
      example = "arch";
      description = ''which distro the current linux is running on
      NOTE: ARCHLINUX installs uses checkupdates to check for updates in the Archlinux Repos, reporting will be 0 if checkupdates is not installed.

      To install it, go ahead and run the following command:
      pacman -S pacman-contrib
      '';
    };
  };
  options.systemHardwareInfo = {
    cpuMake = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ "ryzen" "intel" ]);
      default = null;
      description = "What make is the CPU, e.g. amd Ryzen series, or intel etc.";
    };
    batteries = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = ''
        list of strings containing the battery names from the path `/sys/class/power_supply/<BATTERY_NAME>`
      '';
    };
    gpus = lib.mkOption {
      type = lib.types.listOf lib.types.attrs;
      default = [ ];
      description = ''
        list of attrs set containing the following keys: `name`, `pcie_bus_id`, `pcie_device_id`, `driver`

        `name`
          The name of the GPU, for display purposes.
          example:
            name = "Radeon RX 5700/5700 XT";

        `pcie_device_id`
        `pcie_bus_id`
          The PCIE details for the given GPU, can get this value via `lspci | grep VGA`, where if the first thing in the line is the PCIE slot number
            e.g.
            $ lspci | grep VGA
            0b:00.0 VGA compatible controller: Advanced Micro Devices, Inc. [AMD/ATI] Navi 10 [Radeon RX 5600 OEM/5600 XT / 5700/5700 XT] (rev c1)
          Where 0b:00.0 is of the form `[domain:]bus:device.function`, thus the bus ID is `0b`, and the device ID is `00` in this case
          example:
            pcie_device_id = "0b";
            pcie_bus_id = = "00";

        `driver`
          What driver the GPU is running on, this determines the range of tools to use to query / finetune the given GPU.
          enum:
            ["amdgpu" "nouveau" "nvidia"]
          example:
            driver = "amdgpu";

          When any GPU uses `"nvidia"` on Linux, the host's installed NVIDIA driver is picked up
          automatically: its version comes from the `libnvidia-ml.so.<version>` file in `/usr/lib`,
          `/usr/lib64` or `/usr/lib/x86_64-linux-gnu`, and the matching driver libraries are set up
          via `targets.genericLinux.gpu.nvidia` (needs `--impure`). If no such file exists, the
          switch fails and asks you to install the distro's native NVIDIA driver first.

          Nix-installed apps built with GPU support can then use the NVIDIA GPU (e.g. NVENC in HandBrake), but only after
          running the `sudo .../non-nixos-gpu-setup` command printed during the switch. Run it again
          whenever the switch says the GPU drivers need an update, e.g. after a driver upgrade.
      '';
    };
    networkInterface = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "wlp4s0";
      description = "What is the network interface used";
    };
    disks = lib.mkOption {
      type = lib.types.listOf lib.types.attrs;
      default = [ ];
      description = ''
        list of attrs set containing the following keys: `name`, `mountedPath`, `devicePath`.

        `name`
          The name of the Disk, for display purposes.
          example:
            name = "System";

        `mountedPath`
          Where this disk was mounted.
          example:
            mountedPath = "/";

        `devicePath`
          Actual device path TODO: NOT IN USE YET.
          example:
            devicePath = "/dev/nvme0n1p1";
      '';
    };
  };
  options.customHomeProfile = {
    sslCertsFile = lib.mkOption {
      type = lib.types.str;
      default = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
      description = "The SSL certs path to use";
    };
    systemCtlPath = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "systemctl path";
    };
    GUI = {
      enable = lib.mkEnableOption "check if we should include GUI options for home manager profiles";
      gaming = {
        enable = lib.mkEnableOption "check if we include gaming related options";
        animeGameLauncherRunnerName = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "The runner name for anime game launcher";
        };
      };
      vscode = {
        enable = lib.mkEnableOption "check if vscode should be used and the default editor should be set to code";
        crashReporterUUID = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "The crash reporter UUID to set. if not set, default to a default hardcoded one. You should override this option by generating a UUID via `uuidgen`";
        };
        gitlabIntegration =  {
          enable = lib.mkEnableOption "check if gitlab integration should be installed";
          agenticSuggestions.enable = lib.mkEnableOption "check to enable agentic suggestions via gitlab duo";
        };
        argvParams = lib.mkOption {
          type = lib.types.attrsOf lib.types.anything;
          description = ''
          This configuration file allows you to pass permanent command line arguments to VS Code.
          Only a subset of arguments is currently supported to reduce the likelihood of breaking
          the installation.
          
          PLEASE DO NOT CHANGE WITHOUT UNDERSTANDING THE IMPACT
          
          NOTE: Changing this file requires a restart of VS Code.
          '';
          default = vscodeArgvParamsDefaults;
        };
      };
      communications = {
        ms_teams.enable = lib.mkEnableOption "install Microsoft Teams";
        zoom.enable = lib.mkEnableOption "install zoom";
        discord.enable = lib.mkEnableOption "install discord";
        thunderbird.enable = lib.mkEnableOption "install thunderbird email client";
        slack.enable = lib.mkEnableOption "Install slack";
      };
      libreoffice.enable = lib.mkEnableOption "install libreoffice";
      nextcloudClient.enable = lib.mkEnableOption "install nextcloud client";
      development = {
        apiClient.enable = lib.mkEnableOption "install an API client, the current client used is `bruno`";
      };
      webcamTools.enable = lib.mkEnableOption "enable tools checking webcam";
    };
    corsairKeyboardMouseSupport.enable = lib.mkEnableOption ''
      if true, adds corsair keyboard and mouse support

      TODO: Maybe use home manager's systemd support? need to check if the daemon can be run in userspace first
      May need to set the systemctl path, like mentioned here: https://github.com/nix-community/home-manager/blob/master/modules/systemd.nix#L113-L115      

      Take note that whenever this is first enabled, the daemon must also be started and enabled for the driver to work:
        sudo systemctl enable $HOME/.nix-profile/lib/systemd/system/ckb-next-daemon.service && sudo systemctl start ckb-next-daemon

      After running the abe command, go ahead and start the cbk-next command to open up the settings.

      Similarly when setting it to false, you should also stop and remove the ckb daemon
        sudo systemctl disable ckb-next-daemon && sudo systemctl stop ckb-next-daemon
        
    '';
    git = {
      username = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "The git username to use. if null, dont set any";
      };
      userEmail = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "The git email to use. if null, dont set any";
      };
    };
    golang.enable = lib.mkEnableOption "enable golang configuration";
    latex.enable = lib.mkEnableOption "enable latex configuration";
    node = {
      enable = lib.mkEnableOption "enable node configuration";
      includeFrontendTools = lib.mkEnableOption "Add in vscode frontend tools";
    };
    python.enable = lib.mkEnableOption "enable python configuration";
    rust.enable = lib.mkEnableOption "enable rust configuration";
    ruby.enable = lib.mkEnableOption "enable ruby configuration";
    cloudProviders = {
      aws = {
        enable = lib.mkEnableOption "enable AWS CLI integration";
      };
    };
    databases = {
      postgres.enable = lib.mkEnableOption "Add Postgres to config. Mostly used to allow access to a Postgres client (psql)";
      mariadb.enable = lib.mkEnableOption "Add MariaDB to config. Mostly used to allow access to a MariaDB/MySQL client";
    };
    blurayCd = {
      makemkv.enable = lib.mkEnableOption ''
        enable makemkv that rips to mkv. May require that the `sg` kernel
        module is loaded, for certain drives

        dynamically via
        `modprobe sg`

        or via the command below, followed by a restart of the system
        `echo sg > /etc/modules-load.d/sg.conf`

        makemkv has a free trial over their beta every 30 days, check back
        here if it expires:
        https://forum.makemkv.com/forum/viewtopic.php?f=5&t=1053

        For more info regarding this, read the FAQ about BETA and permanent keys
        https://forum.makemkv.com/forum/viewtopic.php?f=1&t=20579
      '';
      mkvtoolnix.enable = lib.mkEnableOption "enable mkv editing tools";
      handbrake.enable = lib.mkEnableOption "enable transcoder tools";
    };
    musicCd.enable = lib.mkEnableOption "enable audio CD tool";
    cloudDevelopment = {
      k8s = {
        enable = lib.mkEnableOption "enable tools used for k8s development";
        argocd.enable = lib.mkEnableOption "Add argocd tools";
      };
      docker.enable = lib.mkEnableOption "enable tools used for docker installation";
      terraform.enable = lib.mkEnableOption "enable tools used for terraform development";
    };
    passwordManagers = {
      _1password.enable = lib.mkEnableOption "enable 1password";
      bitwarden.enable = lib.mkEnableOption "enable bitwarden";
    };
    llmTools = {
      claude = {
        enable = lib.mkEnableOption "enable claude-code";
        noOverrideSettings = lib.mkEnableOption "don't override settings with nix managed claude-code setting";
      };
      opencode = {
        enable = lib.mkEnableOption "enable opencode";
        noOverrideSettings = lib.mkEnableOption "don't override settings with nix managed opencode setting";
      };
      ollama = {
        enable = lib.mkEnableOption "run a local ollama server for offline LLMs";
        models = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          example = [ "qwen3.6:35b" ];
          description = "ollama models (as named in `ollama list`) to offer in opencode; pull them yourself";
        };
      };
      agentToolkit = {
        enable = lib.mkEnableOption "link the skills from github:eai-org/agent-toolkit";
        rules.enable = lib.mkEnableOption "also link its always-on opinionated rules";
        excludedSkills = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          example = [ "run-nx-checks" ];
          description = "agent-toolkit skills to leave out";
        };
        excludedRules = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          example = [ "plans-directory.md" ];
          description = "agent-toolkit rules to leave out";
        };
      };
    };
  };
  # exposed defaults to args outside.
  # The following keywords can be referenced in the top level scope like so
  # { config, lib, pkgs, <myKeyword>, ... }:
  config._module.args.vscodeArgvParamsDefaults = vscodeArgvParamsDefaults;
}
