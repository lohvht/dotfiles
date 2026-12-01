{ config, lib, pkgs, ... }:
{
  imports = [
    ./claude
    ./opencode
    ./ollama
  ];
}
