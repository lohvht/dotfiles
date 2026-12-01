{ config, lib, pkgs, ... }:
let
  cfg = config.customHomeProfile.llmTools.ollama;
in
{
  config = lib.mkIf cfg.enable {
    services.ollama = {
      enable = true;
      # vulkan is in the binary cache, cuda has to be compiled locally
      acceleration = "vulkan";
      environmentVariables = {
        OLLAMA_CONTEXT_LENGTH = "131072"; # 32768, 65536, 131072, 262144
        OLLAMA_KV_CACHE_TYPE = "q8_0";
      };
    };
  };
}
