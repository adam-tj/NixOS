{ config, pkgs, ... }:

let
  # The absolute path outside of your Git repository
  moduleSource = /home/adam/Linux/denuvo/cpuid_fault_emulation;

  # 1. The kernel module derivation, installed through Kbuild so it gets signed
  #    and a .ko.cer file is generated (required by aggregateModules).
  cpuidModule = config.boot.kernelPackages.callPackage
    ({ kernel, kernelModuleMakeFlags }:
      kernel.stdenv.mkDerivation {
        pname = "cpuid_fault_emulation";
        version = "0.1";
        src = moduleSource;

        # Kernel modules must not be compiled with position-independent code
        hardeningDisable = [ "pic" ];

        nativeBuildInputs = kernel.moduleBuildDependencies;

        makeFlags = kernelModuleMakeFlags ++ [
          "KERNELRELEASE=${kernel.modDirVersion}"
          "INSTALL_MOD_PATH=${placeholder "out"}"
          "DEPMOD=true"
        ];

        # Same as the old buildPhase: make -C <kernel build dir> M=$PWD modules
        buildFlags = [
          "-C" "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
          "M=$(PWD)"
          "modules"
        ];

        # Replaces the hand-written installPhase (no more `install -D ...ko`)
        installTargets = [ "modules_install" ];
        installFlags = [
          "-C" "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
          "M=$(PWD)"
        ];
      })
    { };

  # 2. The toggle script wrapper
  toggleHypervisor = pkgs.writeShellScriptBin "toggle-game-hv" ''
    if [ "$1" = "on" ]; then
      echo "Disabling KVM and loading game hypervisor..."
      modprobe -r kvm_amd kvm
      modprobe cpuid_fault_emulation
    elif [ "$1" = "off" ]; then
      echo "Unloading game hypervisor and restoring KVM..."
      modprobe -r cpuid_fault_emulation
      modprobe kvm_amd kvm
    else
      echo "Usage: toggle-game-hv [on|off]"
      exit 1
    fi
  '';
in
{
  # 3. Build the module against the running kernel package set
  boot.extraModulePackages = [ cpuidModule ];

  # Add the toggle script to system packages
  environment.systemPackages = [ toggleHypervisor ];

  # 4. Allow passwordless sudo for the script
  security.sudo.extraRules = [
    {
      users = [ "adam" ];
      commands = [
        {
          command = "/run/current-system/sw/bin/toggle-game-hv";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
}