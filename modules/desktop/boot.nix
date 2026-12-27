{
  config,
  pkgs,
  lib,
  ...
}:

{
  boot = {
    #kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-bore; # CachyOS Kernel with BORE
    kernelPackages = pkgs.linuxPackages_7_3; # Standard Kernel
    #kernelPackages = pkgs.linuxPackages; # LTS Kernel
    plymouth = {
      enable = true;
      theme = "bgrt";
    };

    # Enable "Silent Boot"
    consoleLogLevel = 0;
    kernelParams = [
      "quiet"
      "splash"
      "boot.shell_on_fail"
      "loglevel=3"
      "rd.systemd.show_status=false"
      "rd.udev.log_level=3"
      "udev.log_priority=3"
      "kvm.enable_virt_at_load=0"

      #AMD anti lockup
      "amdgpu.aspm=0"
      "amdgpu.runpm=0"
      "amdgpu.ppfeaturemask=0xfff73fff"
      # "amdgpu.gpu_recovery=1"

      "nvidia.NVreg_EnableGpuFirmware=0"
      "nvidia.NVreg_PreserveVideoMemoryAllocations=1"
      "nvidia_drm.fbdev=0"
      "nvidia_drm.modeset=1"
      #"initcall_blacklist=simpledrm_init,simpledrm_platform_driver_init"
    ]
    ++ lib.optional (config.specialisation != { }) "clearcpuid=umip"; #Denuvo
    # Hide the OS choice for bootloaders.
    # It's still possible to open the bootloader list by pressing any key
    # It will just not appear on screen unless a key is pressed

    loader = {
      timeout = 10;
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
  };

  #systemd.package = pkgs.cachyosKernels.systemd-with-signed-bootloader;

  # specialisation.easy-anti-cheat.configuration =
  #   let
  #     serviceName = "easyanticheat_eos";
  #     serviceBinary = "/usr/local/bin/${serviceName}";
  #     serviceLibraries = [
  #       config.systemd.package
  #       pkgs.stdenv.cc.cc.lib
  #     ];
  #   in
  #   {
  #     system.nixos.tags = [ "eac" ];

  #     boot = {
  #       kernelPackages = lib.mkOverride 49 pkgs.cachyosKernels.linuxPackages-cachyos-eac;

  #       kernelParams = lib.mkAfter [
  #         "lockdown=integrity"
  #         "iommu.passthrough=0"
  #         "amd_iommu=force_isolation"
  #         "intel_iommu=on"
  #         "module.sig_enforce=1"
  #         "sysctl.kernel.kexec_load_disabled=1"
  #         "cpufreq.default_governor=performance"
  #       ];

  #       kexec.enable = false;

  #       # Prebuilt kernel: no patches or extra modules
  #       kernelPatches = lib.mkForce [ ];
  #       extraModulePackages = lib.mkForce [ ];
  #     };

  #     security.lsm = lib.mkForce [
  #       "landlock"
  #       "lockdown"
  #       "yama"
  #       "integrity"
  #       "bpf"
  #     ];

  #     hardware = {
  #       xone.enable = lib.mkForce false;
  #       xpadneo.enable = lib.mkForce false;
  #     };

  #     # Pulls in cpupower, which breaks with this package
  #     powerManagement.cpuFreqGovernor = lib.mkForce null;

  #     # --- EAC service ---

  #     # Needed by the EAC installer
  #     security.polkit.enablePkexecWrapper = true;

  #     programs.nix-ld = {
  #       enable = true;
  #       libraries = serviceLibraries;
  #     };

  #     # Directories the installer writes into
  #     systemd.tmpfiles.rules = [
  #       "d /usr/local/bin 0755 root root -"
  #       "d /usr/lib/systemd/system/sockets.target.d 0755 root root -"
  #     ];

  #     systemd.sockets.${serviceName} = {
  #       wantedBy = [ "sockets.target" ];
  #       socketConfig.ListenSequentialPacket = "@${serviceName}";
  #     };

  #     systemd.services.${serviceName} = {
  #       description = "Easy Anti-Cheat (Epic Online Services)";
  #       requires = [ "${serviceName}.socket" ];
  #       startLimitIntervalSec = 10;
  #       startLimitBurst = 20;
  #       # Does nothing until the installer has placed the binary
  #       unitConfig.ConditionPathExists = serviceBinary;
  #       environment = {
  #         EAC_MODE_SERVICE = "1";
  #         NIX_LD = pkgs.stdenv.cc.bintools.dynamicLinker;
  #         NIX_LD_LIBRARY_PATH = lib.makeLibraryPath serviceLibraries;
  #       };
  #       serviceConfig = {
  #         ExecStart = serviceBinary;
  #         Type = "notify";
  #         NonBlocking = true;
  #         TimeoutStartSec = 10;
  #       };
  #     };
  #   };
}
