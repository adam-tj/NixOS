{ pkgs, inputs, ... }:

{
  # Overlay to patch mutter globally so GNOME Shell uses the modified build
  nixpkgs.overlays = [
    (final: prev: {
      mutter = prev.mutter.overrideAttrs (oldAttrs: {
        patches = (oldAttrs.patches or [ ]) ++ [
          ../../patches/mutter-hdr.patch
        ];
      });
    })
  ];

  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # To disable installing GNOME's suite of applications
  # and only be left with GNOME shell.
  services.gnome.core-developer-tools.enable = false;
  services.gnome.games.enable = false;
  environment.gnome.excludePackages = with pkgs; [
    epiphany
    gnome-calculator
    gnome-connections
    gnome-console
    gnome-contacts
    gnome-tour
    gnome-user-docs
    gnome-maps
    gnome-software
    gnome-system-monitor
    showtime
    simple-scan
  ];
  #programs.ssh.askPassword = pkgs.lib.mkForce "${pkgs.kdePackages.ksshaskpass.out}/bin/ksshaskpass";

  environment.systemPackages = with pkgs; [
    # Core Utilities & Desktop Applications
    dconf-editor
    gdm-settings
    gnome-firmware
    gnome-mines
    gnome-tweaks
    hydrapaper
    karere
    mission-center
    nocturne
    pinta
    quadrapassel
    resources
    #kdePackages.ark

    # GNOME Extensions
    # General
    gnomeExtensions.clipboard-history
    gnomeExtensions.ddterm
    gnomeExtensions.desktop-clock
    gnomeExtensions.gsconnect
    gnomeExtensions.hide-cursor
    gnomeExtensions.just-perfection
    gnomeExtensions.keep-pinned-apps-in-appgrid
    gnomeExtensions.quick-exit
    gnomeExtensions.rounded-window-corners-reborn
    gnomeExtensions.wiggly
    gnomeExtensions.wi-fi-hotspot-quick-settings

    # Quick Settings Menu
    gnomeExtensions.bluetooth-quick-connect
    gnomeExtensions.display-configuration-switcher
    gnomeExtensions.hide-power-mode
    gnomeExtensions.power-off-options
    gnomeExtensions.quick-settings-audio-devices-hider
    gnomeExtensions.quick-settings-audio-panel
    gnomeExtensions.quick-settings-tray
    gnomeExtensions.sanket

    # Top bar
    gnomeExtensions.arcmenu
    gnomeExtensions.app-icons-taskbar
    gnomeExtensions.appindicator
    gnomeExtensions.custom-hot-corners-extended
    gnomeExtensions.dash-to-panel
    gnomeExtensions.mantel
    gnomeExtensions.panel-scroll
    gnomeExtensions.simpleweather
    gnomeExtensions.status-area-horizontal-spacing
    gnomeExtensions.status-tray
    gnomeExtensions.top-bar-organizer-plus
    gnomeExtensions.zen-top-bar

    inputs.nixos-update-checker.packages.${pkgs.stdenv.hostPlatform.system}.default

  ];
}
