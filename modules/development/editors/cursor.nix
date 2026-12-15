{ pkgs, ... }:

{
  environment.systemPackages = [
    # Cursor — AI-powered code editor
    pkgs.unstable.code-cursor
  ];
}
