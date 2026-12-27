{ pkgs, pkgsUnstable, pkgsWithSVP, pkgsWithBgrt, pkgsWithMpvVs, ... }:

{
  environment.systemPackages =
    with pkgs;
    [
      appimage-run
      btop
      distrobox dysk
      e2fsprogs
      fastfetch
      gh git gnugrep gocryptfs
      htop
      irssi
      killall
      lsof
      micro
      nixd nixfmt nix-ld nh nom nvd nix-tree
      ocl-icd opencl-headers # openrgb-with-all-plugins
      pulseaudio pciutils
      rar
      swtpm
      usbutils
      vulkan-tools
      wget
    ];
}
