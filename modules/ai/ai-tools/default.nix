{ lib, pkgs, ... }:
let
  tools = {
    auggie = pkgs.callPackage ./auggie.nix {};
    cline = pkgs.callPackage ./cline.nix {};
    droid = pkgs.callPackage ./droid.nix {};
    grok-bot = pkgs.callPackage ./grok-bot.nix {};
    junie = pkgs.callPackage ./junie.nix {};
    kimi-code = pkgs.callPackage ./kimi-code.nix {};
    mimo-code = pkgs.callPackage ./mimo-code.nix {};
    muse = pkgs.callPackage ./muse.nix {};
    openhands-cli = pkgs.callPackage ./openhands-cli.nix {};
  };
in
{
  environment.systemPackages = lib.attrValues tools;
}
