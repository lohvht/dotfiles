{ config, lib, pkgs, ... }:
let
  cfg = config.customHomeProfile.llmTools.opencode;
  isVSCodeEnable = config.customHomeProfile.GUI.enable && config.customHomeProfile.GUI.vscode.enable;

  # Mirrors upstream's install.sh: each skill dir is linked from the pinned source,
  # into Claude's skills dir and the agent-neutral ~/.agents/skills.
  agentToolkitCfg = config.customHomeProfile.llmTools.agentToolkit;
  ollamaCfg = config.customHomeProfile.llmTools.ollama;
  ollamaSvc = config.services.ollama;
  ollamaContextLen = lib.toInt (ollamaSvc.environmentVariables.OLLAMA_CONTEXT_LENGTH or "4096");
  toolkitSrc = pkgs.agent-toolkit-src;
  toolkitSkills = lib.mapAttrs (name: _: "${toolkitSrc}/skills/${name}") (
    lib.filterAttrs (name: type: type == "directory" && !(builtins.elem name agentToolkitCfg.excludedSkills))
      (builtins.readDir "${toolkitSrc}/skills")
  );
  toolkitRules = lib.mapAttrs (name: _: "${toolkitSrc}/rules/${name}") (
    lib.filterAttrs (name: type: type == "regular" && !(builtins.elem name agentToolkitCfg.excludedRules))
      (builtins.readDir "${toolkitSrc}/rules")
  );

  shell_extracommon_str = ''
    ########## Module llmTools.opencode Init Extra Start ##########
    ########## Module llmTools.opencode Init Extra End ##########
  '';
in
{
  config = lib.mkIf cfg.enable (lib.mkMerge [
    {
      programs.opencode = {
        enable = true;
      };
      programs.bash.initExtra = shell_extracommon_str;
      programs.zsh.initContent = shell_extracommon_str;
    }
    (lib.mkIf (!cfg.noOverrideSettings) {
      programs.opencode = {
        enableMcpIntegration = true;
        # settings = {
        #   theme = "auto";
        #   includeCoAuthoredBy = false;
        #   permissions.defaultMode = "default";
        #   sandbox.autoAllowBashIfSandboxed = false;
        #   promptSuggestionEnabled = false;
        # };
      };
    })
    (lib.mkIf (ollamaCfg.enable && ollamaCfg.models != [ ]) {
      programs.opencode.settings.provider.ollama = {
        npm = "@ai-sdk/openai-compatible";
        name = "Ollama (local)";
        options.baseURL = "http://${ollamaSvc.host}:${toString ollamaSvc.port}/v1";
        models = lib.genAttrs ollamaCfg.models (_: {
          tool_call = true;
          limit = {
            context = ollamaContextLen;
            output = 16384;
          };
        });
      };
    })
    (lib.mkIf agentToolkitCfg.enable {
      programs.opencode.skills = toolkitSkills;
    })
    (lib.mkIf (agentToolkitCfg.enable && agentToolkitCfg.rules.enable) {
      programs.opencode.settings.instructions = lib.attrValues toolkitRules;
    })
    # (lib.mkIf isVSCodeEnable {
    #   programs.vscodium = {
    #     profiles.default.extensions = [
    #       pkgs.nix-vscode-extensions.vscode-marketplace.anthropic.opencode
    #     ];
    #   };
    # })
  ]);
}
