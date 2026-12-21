{
  settings,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  inherit (lib) optionals mkIf;
in
{
  imports = optionals (settings.modules.ai.enable) [
    ./ollama.nix
    ./claude-code.nix
    ./gemini-cli.nix
    ./ai-tools
  ];

  # What this does?
  # environment.persistence."/persist" = {
  #   users.${settings.user.username} = {
  #     directories = [
  #       ".gemini"
  #       ".claude"
  #     ];
  #     files = [
  #       ".claude.json"
  #     ];
  #   };
  # };
  environment.systemPackages = with pkgs; [
    inputs.delta.packages.${pkgs.stdenv.hostPlatform.system}.delta
  ];
}
