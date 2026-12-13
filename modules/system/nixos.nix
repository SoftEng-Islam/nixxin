{
  settings,
  lib,
  pkgs,
  ...
}:
let
  _docs = settings.modules.system.docs;
  HOME = settings.HOME;
  nixfmtPackage = if pkgs ? nixfmt then pkgs.nixfmt else pkgs.nixfmt-rfc-style;
in
{

  # For Faster Rebuilding Disable These
  documentation = {
    enable = _docs.enable;
    doc.enable = _docs.doc.enable;
    man.enable = _docs.man.enable;
    man.cache.enable = _docs.man.generateCaches;
    dev.enable = _docs.dev.enable;
    info.enable = _docs.info.enable;
    nixos.enable = _docs.nixos.enable;
  };

  nix.package = pkgs.nixVersions.latest;
  nix.gc.automatic = false;
  nix.gc.dates = "03:15";
  nix.gc.options = "--delete-older-than 14d";
  nix = {
    settings = {
      # Tell nix to use the xdg spec for base directories
      # while transitioning, any state must be carried over
      # manually, as Nix won't do it for us.
      use-xdg-base-directories = true;

      lint-url-literals = "fatal";

      # Automatically optimise symlinks
      auto-optimise-store = true;

      # Allow sudo users to mark the following values as trusted
      allowed-users = [
        "root"
        "@wheel"
        "nix-builder"
      ];

      # Only allow sudo users to manage the nix store
      trusted-users = [
        "root"
        "@wheel"
        "nix-builder"
      ];

      # Tuned for Ryzen 5 3400G (4C/8T, ~13 GiB usable RAM) so local builds
      # stay responsive and avoid OOM on heavy C++/Rust derivations.
      max-jobs = 4;
      cores = 2;

      # Always build inside sandboxed environments
      sandbox = true;
      sandbox-fallback = false;

      # Supported system features (mkForce avoids merging unwanted defaults)
      system-features = lib.mkForce [
        "benchmark"
        "cgroups"
        "kvm"
        "nixos"
        "reproducible-paths"
        "sandbox"
      ];

      # ---- Fast-internet tuning ----
      fallback = true;
      stalled-download-timeout = 60;
      connect-timeout = 15;
      max-substitution-jobs = 16;
      narinfo-cache-negative-ttl = 3600;
      tarball-ttl = 3600;

      # Keep derivations for direnv; fast internet can re-fetch build outputs.
      keep-outputs = false;
      keep-derivations = true;

      # Trigger automatic GC mid-build if free space drops below 1 GiB.
      min-free = 1073741824;
      max-free = 5368709120;

      # Don't warn me that my git tree is dirty, I know.
      warn-dirty = false;

      download-buffer-size = 536870912; # 512MiB

      # Use binary cache, this is not Gentoo
      # external builders can also pick up those substituters
      builders-use-substitutes = true;

      http-connections = 25;

      extra-sandbox-paths = [
        "/dev/kfd"
        "/sys/devices/virtual/kfd"
        "/dev/dri"
        "/run/opengl-driver"
        "/run/binfmt"
      ];

      # Enable flakes
      experimental-features = [
        "nix-command"
        "flakes"
        "pipe-operators"
      ];

      trusted-substituters = [ "https://nix-community.cachix.org" ];
      # cache.nixos.org is included by NixOS default; Noctalia and WezTerm
      # caches are appended in their respective modules.
      extra-substituters = [
        "https://cache.lantian.pub/lantian"
        "https://nix-community.cachix.org"
        "https://hyprland.cachix.org"
        "https://nixpkgs-python.cachix.org"
        "https://nixpkgs-wayland.cachix.org"
        "https://yazi.cachix.org"
      ];

      extra-trusted-public-keys = [
        "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "nixpkgs-wayland.cachix.org-1:3lwxaILxMRkVhehr5StQprHdEo4IrE8sRho9R9HOLYA="
        "nixpkgs-python.cachix.org-1:hxjI7pFxTyuTHn2NkvWCrAUcNZLNS3ZAvfYNuYifcEU="
        "yazi.cachix.org-1:Dcdz63NZKfvUCbDGngQDAZq6kOroIrFoyO064uvLh8k="
      ];
    };

  };

  nixpkgs = {
    hostPlatform = lib.mkDefault "${settings.system.architecture}";
    config = {
      # "new" uses current nixpkgs ROCm; "old" is pinned in modules/system/ROCM.nix.
      rocmSupport = settings.modules.system.rocm == "new";

      # Allow broken packages to be built. Setting this to false means packages
      # will refuse to evaluate sometimes, but only if they have been marked as
      # broken for a specific reason. At that point we can either try to solve
      # the breakage, or get rid of the package entirely.
      allowBroken = false;
      allowUnsupportedSystem = true;

      # Really a pain in the ass to deal with when disabled. True means
      # we are able to build unfree packages without explicitly allowing
      # each unfree package.
      allowUnfree = true;

      # Default to none, add more as necessary. This is usually where
      # electron packages go when they reach EOL.
      permittedInsecurePackages = [ ];

      # Nixpkgs sets internal package aliases to ease migration from other
      # distributions easier, or for convenience's sake. Even though the manual
      # and the description for this option recommends this to be true, I prefer
      # explicit naming conventions, i.e., no aliases.
      # allowAliases = false;

      # Enable parallel building by default. This, in theory, should speed up building
      # derivations, especially rust ones. However setting this to true causes a mass rebuild
      # of the *entire* system closure, so it must be handled with proper care.
      enableParallelBuildingByDefault = false;

      # List of derivation warnings to display while rebuilding.
      #  See: <https://github.com/NixOS/nixpkgs/blob/master/pkgs/stdenv/generic/check-meta.nix>
      # NOTE: "maintainerless" can be added to emit warnings
      # about packages without maintainers but it seems to me
      # like there are more packages without maintainers than
      # with maintainers, so it's disabled for the time being.
      showDerivationWarnings = [ ];
    };
  };

  # Upgrade System
  system = {
    autoUpgrade = {
      enable = settings.system.upgrade.enable or false;
      dates = "weekly";
      allowReboot = settings.system.upgrade.allowReboot or false;
      flake = "${HOME}/nixxin";
      operation = "switch";
      flags = [
        "--update-input"
        "nixpkgs"
        "--commit-lock-file"
      ];
    };
    stateVersion = settings.system.stateVersion;
  };

  # Nicely reload system units when changing configs
  # systemd.user.startServices = "sd-switch";

  # ------------------------------------------------
  # ---- Enable "nh" nix cli helper.
  # ------------------------------------------------
  # Alternative for `$ sudo nixos-rebuild switch --flake .#nixos`
  # nh os switch .#nixos
  # Or using an environment variable
  # environment.variables.FLAKE = "/home/${settings.user.username}/nixxin";
  # Than you can just run: nh os switch -H default
  # -H => is for hostname, Like in your terminal => `user@hostname`
  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 7d --keep 5";
    flake = "${HOME}/nixxin";
  };

  programs.command-not-found.enable = false;
  programs.fuse.userAllowOther = true;

  # See https://nix.dev/permalink/stub-ld.
  #? what is nix-ld?
  # Nix-ld is a tool that allows you to run unpatched dynamic binaries on NixOS.
  # It works by creating a profile that contains the necessary libraries and
  # environment variables to run the binary.
  # It is similar to the `nix run` command, but it does not require
  # the binary to be built with Nix.
  programs.nix-ld = {
    enable = true;
    # Minimal set of libraries for nix-ld.
    # Each library here adds symlinks to the user environment.
    # Only include what's actually needed for unpatched binaries.
    # Removed: gcc (duplicate), glibc_multi, stdenv.cc, stdenv.cc.cc (compilers
    #   belong in environment.systemPackages, not nix-ld), libpng12, systemd,
    #   util-linux, acl, attr, curl, libssh, libva-utils,
    #   vulkan-validation-layers, vulkan-extension-layer (dev/debug only)
    libraries = with pkgs; [
      # Core runtime libraries
      stdenv.cc.cc.lib # libstdc++
      libgcc # libgcc_s

      # Common shared libraries needed by unpatched binaries
      zlib
      zstd
      xz
      bzip2
      openssl
      fontconfig
      freetype
      glib
      libxml2

      # X11/Wayland libraries
      libx11
      libxext
      libxrender
      libxrandr
      libsm
      libice
      libfontenc

      # GPU/Graphics libraries
      libGL
      libdrm
      libva
      vulkan-loader
      pipewire
      sqlite
      mesa
      mesa_i686
      ocl-icd
      llvmPackages.openmp
    ];
  };

  # List services that you want to enable:
  services = {
    accounts-daemon.enable = true;
    udisks2.enable = true;
    fwupd.enable = true; # Firmware update daemon --- IGNORE ---

    # The color management daemon.
    colord.enable = true;

    # An automatic device mounting daemon.
    devmon.enable = true;

    # A userspace virtual filesystem.
    gvfs.enable = true; # A lot of mpris packages require it.

    # Printing support through the CUPS daemon.
    # printing.enable = false; # Enable CUPS to print documents.
  };

  environment.variables = {
    NIX_AUTO_RUN = "1"; # auto-run programs using nix-index-database
    NIXPKGS_ALLOW_UNFREE = "1"; # support for non-free (proprietary) software.
    # NIXPKGS_ALLOW_BROKEN = "1"; # allow broken packages to be installed.
    # NIXPKGS_ALLOW_UNFREE_OVERLAYS = "1"; # allow unfree overlays to be used.
    # NIXPKGS_ALLOW_BROKEN_OVERLAYS = "1"; # allow broken overlays to be used.
    NIXPKGS_ALLOW_UNSUPPORTED_SYSTEM = "1";
  };

  home-manager.users.${settings.user.username} = {
    programs.home-manager.enable = true;
    home = {
      sessionPath = [
        "${HOME}/.bin"
        "${HOME}/.local/bin"
        "${HOME}/.cargo/bin"
        "${HOME}/.go/bin"
      ];

      sessionVariables = {
        # Set the default pager to less
        # This is useful for programs that use a pager, such as `man` or `git log`
        # It allows you to scroll through the output using the arrow keys or page up
        # and page down keys.
        # You can also use the space bar to scroll down one page at a time.
        # You can also use the `q` key to quit the pager.
        PAGER = "less";

        LESS = "-R";
        VIRTUAL_ENV_DISABLE_PROMPT = "1";
        PIPENV_SHELL_FANCY = "1";
        ERL_AFLAGS = "-kernel shell_history enabled";
      };
    };
  };

  environment.systemPackages = with pkgs; [
    # Nix Related Packages
    cached-nix-shell # fast nix-shell scripts
    home-manager # A Nix-based user environment configurator
    inxi # Full featured CLI system information tool
    nix-bash-completions # Bash completions for Nix, NixOS, and NixOps
    nix-btm # Rust tool to monitor Nix processes
    nix-direnv # Fast, persistent use_nix implementation for direnv
    nix-doc # Interactive Nix documentation tool
    nix-index # A files database for nixpkgs
    nix-output-monitor # Processes output of Nix commands to show helpful and pretty information
    nix-prefetch # Prefetch any fetcher function call, e.g. package sources
    nix-prefetch-git # Script used to obtain source hashes for fetchgit
    nix-prefetch-github # Prefetch sources from github
    nix-tree # Interactively browse a Nix store paths dependencies
    nixos-install-tools # The essential commands from the NixOS installer as a package
    nixos-shell # Spawns lightweight nixos vms in a shell
    nixpkgs-lint # A utility for Nixpkgs contributors to check Nixpkgs for common errors
    nixpkgs-review
    statix # Lints and suggestions for the nix programming language
    deadnix
    cachix

    # Nix language server
    nixd # Feature-rich Nix language server interoperating with C++ nix
    nixfmtPackage
    nil # Yet another language server for Nix
    niv

    # Nix Formatters
    nixdoc # Generate documentation for Nix functions

    nix-converter

    watchexec
    entr
  ];
}
