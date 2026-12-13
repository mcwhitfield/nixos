{
  self,
  pkgs,
  config,
  domain,
  ...
}: let
  inherit (self.lib) mkIf mkOption types;
  inherit (self.lib.attrsets) attrByPath setAttrByPath;
  configKey = [domain "hardware" "framework-12"];
  cfg = attrByPath configKey {} config;
in {
  options = setAttrByPath configKey {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Common configuration for Framework 12 laptop hardware support.
      '';
    };
  };

  config = mkIf (cfg.enable) {
    boot = {
      binfmt.emulatedSystems = ["aarch64-linux"];
      extraModprobeConfig = "options iwlwifi disable_11ax=1 bt_coex_active=0";
      initrd.availableKernelModules = ["xhci_pci" "thunderbolt" "nvme" "usb_storage" "sd_mod"];
      kernelModules = ["kvm-intel"];
      # Use S3 deep sleep instead of s2idle to significantly reduce suspend battery drain
      # on Framework 12th-gen Intel hardware.
      kernelParams = ["mem_sleep_default=deep"];
    };
    hardware.enableRedistributableFirmware = true;
    hardware.cpu.intel.updateMicrocode = true;
    nixpkgs.hostPlatform = "x86_64-linux";
    services = {
      fwupd.enable = true;
      physlock.lockOn.suspend = true;
      power-profiles-daemon.enable = true;
      upower.enable = true;
    };
    ${domain} = {
      networking.nat.externalInterface = "wlp166s0";
      persist.directories = [
        "/var/lib/fprint"
        "/var/lib/fwupd"
        "/var/lib/upower"
      ];
    };
  };
}
