{ nixgl }:
{ config, pkgs, ... }:

let
  firefoxProfile = ".mozilla/firefox/nixprofile";
  mkFirefoxAddons = addons :
    let
      mkAddon = { id, name, private ? false, extraConfig ? {} }: {
        "${id}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/${name}/latest.xpi";
          installation_mode = "force_installed";
          allowed_in_private_browsing = private;
        } // extraConfig;
      };
    in
    builtins.foldl' (acc: addon: acc // mkAddon addon) {} addons;

  mkSymlink = link : config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/${link}";
in
{
  imports = [ ./home-shared.nix ];

  home.homeDirectory = "/home/ericlee";

  targets.genericLinux = {
    enable = true;
    nixGL = {
      packages = nixgl.packages;
      defaultWrapper = "mesa";
    };
  };

  # Make Nix apps show in various DEs
  xdg.enable = true;
  xdg.mime.enable = true;
  xdg.systemDirs.data = [ "${config.home.homeDirectory}/.nix-profile/share/applications" ];

  xdg.desktopEntries = {
    obsidian = {
      name = "Obsidian";
      type = "Application";
      comment = "Knowledge base";
      categories = [ "Office" ];
      exec = "obsidian --no-sandbox --ozone-platform=wayland --ozone-platform-hint=auto --enable-features=UseOzonePlatform,WaylandWindowDecorations %U";
      icon = "obsidian";
      mimeType = ["x-scheme-handler/obsidian"];
    };

    # Don't open new instance of BlueBubbles if already open
    # Doesn't work if BlueBubbles is minimized
    bluebubbles = {
      name = "BlueBubbles";
      type = "Application";
      comment = "BlueBubbles client for Linux";
      categories = [ "Network" "InstantMessaging" "Chat" ];
      exec = "sh -c \"pgrep bluebubbles && swaymsg '[title=BlueBubbles]' focus || exec bluebubbles\"";
      icon = "bluebubbles";
    };
  };

  # Mailto Thunderbird
  # xdg.mimeApps = {
  #   enable = true;
  #   defaultApplications = {
  #     "image/png" = "org.gnome.Loupe.desktop";
  #     "image/gif" = "org.gnome.Loupe.desktop";
  #     "image/jpeg" = "org.gnome.Loupe.desktop";
  #     "image/jpg" = "org.gnome.Loupe.desktop";
  #     "application/pdf" = ["zathura.desktop" "org.gnome.Evince.desktop" "firefox.desktop"];
  #     "x-scheme-handler/http" = "firefox.desktop";
  #   };
  # };
  
  nixpkgs.config.allowUnfree = true;

  home.packages =
    with pkgs;
    [
      gcc gnumake unrar qemu_kvm virt-manager
      protonmail-bridge

      # TODO: Unwrap when https://github.com/NixOS/nixpkgs/pull/607213 merges
      (proton-vpn.overrideAttrs { dontCheckPythonMetadata = true; })

      libreoffice
      gimp

      # TODO: Uncomment when https://github.com/NixOS/nixpkgs/pull/607160 merges
      # solaar

      # TODO: Unwrap when https://github.com/NixOS/nixpkgs/pull/607361 merges
      (everest-mons.overrideAttrs { dontCheckPythonMetadata = true; })

      transmission_4
      thunderbird-bin meslo-lgs-nf zathura
      tesseract libqalculate copyq feh
      awww rofi mako grim slurp hypridle kanshi foot
      networkmanager bluez bluez-tools blueman pavucontrol
      godot_4 tigervnc cryptomator emacs-pgtk
      bubblewrap socat

      # TODO: Uncomment on zotero 11.0.0, nix eval --raw "github:NixOS/nixpkgs/master#zotero.version"
      # zotero

      # aseprite
    ] ++
    (map config.lib.nixGL.wrap [
      waybar obs-studio slack steam spotify mpv
      signal-desktop webcord-vencord alacritty telegram-desktop
      wezterm reaper jellyfin-media-player
      lunar-client obsidian bluebubbles bluejay
    ]);

  # services.ollama = {
  #   enable = true;
  #   acceleration = "rocm";
  #   environmentVariables = {
  #     # Required for Framework 13 AMD iGPU to be recognized
  #     HSA_OVERRIDE_GFX_VERSION = "11.0.2";
  #     # 2 Gb limit so my GPU doesn't go kaboom
  #     OLLAMA_GPU_OVERHEAD = "2147483648";
  #     # HSA_ENABLE_SDMA = "0";
  #   };
  # };

  home.file = {
    "${firefoxProfile}/chrome".source = ../firefox/chrome;
    "${firefoxProfile}/user.js".source = ../firefox/user.js;

    ".config/sway/config".source = mkSymlink "sway.cfg";
    ".config/hypr".source = ../hypr;
    ".config/waybar".source = mkSymlink "waybar";
    ".config/rofi/config.rasi".source = ../rofi.rasi;
    ".config/mako/config".source = ../mako.cfg;
    ".config/kanshi/config".source = ../kanshi.cfg;
    ".config/foot/foot.ini".source = ../foot.ini;
    ".config/wezterm/wezterm.lua".source = ../wezterm.lua;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    config.global.hide_env_diff = true;
  };

  programs.firefox = {
    enable = true;
    package = (config.lib.nixGL.wrap pkgs.firefox);

    # Legacy behavior, new XDG compliant one is "${config.xdg.configHome}/mozilla/firefox"
    configPath = ".mozilla/firefox";

    profiles.nixprofile = {
      search = {
        engines = {
          "Kagi" = {
            urls = [{
              template = "https://kagi.com/search";
              params = [ { name = "q"; value = "{searchTerms}"; } ];
            }];
            icon = "https://assets.kagi.com/v1/kagi_assets/logos/yellow_3.svg";
            updateInterval = 24 * 60 * 60 * 1000; # Daily
            definedAliases = [ "@kagi" ];
          };
        };
        default = "Kagi";
        privateDefault = "ddg";
        force = true;
      };

      settings = {
        # TODO: Investigate these
        # https://wiki.archlinux.org/title/Firefox#Hardware_video_acceleration
        "layers.acceleration.force-enabled" = true;
        "media.ffmpeg.vaapi.enabled" = true;
        "gfx.webrender.all" = true;
        "webgl.force-enabled" = true;
        "media.hardware-video-decoding.force-enabled" = true;
      };
    };

    # TODO: Firefox Containers

    policies.ExtensionSettings = mkFirefoxAddons [
      { name = "ublock-origin";                  id = "uBlock0@raymondhill.net";                private = true; }
      { name = "bitwarden-password-manager";     id = "{446900e4-71c2-419f-a6a7-df9c091e268b}"; private = true; }
      { name = "vimium-ff";                      id = "{d7742d87-e61d-4b78-b8a1-b469842139fa}"; private = true; }
      { name = "darkreader";                     id = "addon@darkreader.org"; }
      { name = "auto-tab-discard";               id = "{c2c003ee-bd69-42a2-b0e9-6f34222cb046}"; }
      { name = "kagi-privacy-pass";              id = "privacypass@kagi.com"; }
      { name = "sidebery";                       id = "{3c078156-979c-498b-8990-85f7987dd929}"; }
      { name = "sponsorblock";                   id = "sponsorBlocker@ajay.app"; }
      { name = "tweaks-for-youtube";             id = "{84c8edb0-65ca-43a5-bc53-0e80f41486e1}"; }
      { name = "forest-stay-focused-be-present"; id = "@forest-firefox-addon"; }
      { name = "return-youtube-dislikes";        id = "{762f9885-5a13-4abd-9c77-433dcd38b8fd}"; }
      { name = "multi-account-containers";       id = "@testpilot-containers"; }
    ];
  };
}

