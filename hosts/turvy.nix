{
  domain,
  nixosHardware,
  ...
}: {
  imports = [
    nixosHardware.nixosModules.framework-12th-gen-intel
  ];

  networking.hostName = "turvy";
  networking.hostId = "30ef06a8";
  nixpkgs.hostPlatform = "x86_64-linux";
  hardware.flipperzero.enable = true;
  services.blueman.enable = true;
  services.cpupower-gui.enable = true;
  services.thermald.enable = true;

  # Workaround for cpupower-gui 1.0.0 crashing under Python 3.14's stricter argparse validation
  # (action="store_true" is invalid for positional arguments).
  nixpkgs.overlays = [
    (_final: prev: {
      cpupower-gui = prev.cpupower-gui.overrideAttrs (old: {
        postPatch =
          (old.postPatch or "")
          + ''
            substituteInPlace cpupower_gui/cpupower-gui.in \
              --replace-fail \
                '"apply", action="store_true", help="apply cpupower configuration",' \
                '"--apply", action="store_true", default=True, help="apply cpupower configuration",'
          '';
      });
    })
  ];

  ${domain} = {
    boot.systemd-boot.enable = true;
    disko = {
      disk = "/dev/disk/by-id/nvme-WDS200T1X0E-00AFY0_21213D800491";
      tmpfs.maxSize = "16G";
    };
    hardware.framework-12.enable = true;
    steam.enable = true;
    workstation = {
      enable = true;
      gnome.enable = true;
      gdm.enable = true;
      hyprland.enable = true;
      defaultSession = "hyprland";
    };
    utils.enable = false;
  };
}
