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
      #gcc gnumake
      gh git gnugrep gocryptfs
      htop
      irssi
      jdk25
      killall
      lsof
      mlocate
      nil nixd nixfmt nix-ld neovim-unwrapped nh nom nvd nix-tree
      ocl-icd opencl-headers # openrgb-with-all-plugins
      pulseaudio pciutils
      rar
      swtpm
      usbutils
      vulkan-tools
      wget
    ];
}
