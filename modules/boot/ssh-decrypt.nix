{
  self,
  config,
  domain,
  ...
}: let
  inherit (builtins) baseNameOf;
  inherit (self.lib) mkIf mkMerge mkOption types;
  inherit (self.lib.attrsets) attrByPath mapToAttrs setAttrByPath;
  configKey = [domain "boot" "ssh-decrypt"];
  cfg = attrByPath configKey {} config;
  interface = config.${domain}.networking.nat.externalInterface;
in {
  options = setAttrByPath configKey {
    enable = mkOption {
      type = types.bool;
      default = !(config.${domain}.workstation.enable || config.boot.isContainer);
      description = ''
        Ship an SSH daemon in the initramfs to allow remote decryption of boot drives.
      '';
    };
    secretsOnly = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Attempt a workaround for https://github.com/ryantm/agenix/issues/193. When changing
        keys, build once with this enabled, then disable.
      '';
    };
    port = mkOption {
      type = types.port;
      default = 2222;
      description = ''
        Synonym of boot.initrd.network.ssh.port.

        The port that the boot-time SSH daemon will listen on. Should be something other than 22
        to avoid host-key confusion, since the boot-time daemon and normal run-time daemon Should
        use different keys.
      '';
    };
    command = mkOption {
      type = types.lines;
      default = ''
        zpool import -a
        echo "zfs load-key -a && killall zfs && exit" >> /root/.profile
      '';
      description = ''
        Synonym of boot.initrd.network.postCommands.

        A shell script to be executed when SSH connects. Should:
          - Perform the necessary operations to unlock encrypted drives
          - Signal the init process to continue somehow.

        The default value is functional for ZFS native-encrypted volumes; other approaches will need
        to change this.
      '';
    };
    hostKeys = mkOption {
      type = types.listOf types.str;
      default = let
        key = algo: "/etc/ssh/ssh-host-${config.networking.hostName}-initrd-${algo}";
      in [(key "rsa") (key "ed25519")];
      description = ''
        Synonym of boot.initrd.network.ssh.hostKeys with better defaults.

        Path to (pre-existing) SSH host keys on the target system. Must be unquoted strings,
        otherwise you'll run into issues with boot.initrd.secrets. The keys are copied to initrd
        from the path specified.
      '';
    };
    authorizedKeys = mkOption {
      type = types.listOf types.str;
      default = config.${domain}.admins.publicKeys.texts;
      description = ''
        Synonym of boot.initrd.network.ssh.authorizedKeys with better defaults.

        Authorized keys for the root user on initrd.
      '';
    };
  };

  config = mkIf (cfg.enable) (mkMerge [
    {
      age.secrets = let
        mkSecret = path: {
          name = baseNameOf path;
          value = {
            path = path;
            file = self.secrets.${baseNameOf path};
            symlink = false;
          };
        };
      in
        mapToAttrs mkSecret cfg.hostKeys;
    }
    (mkIf (cfg.enable && !cfg.secretsOnly) {
      boot.initrd = {
        network = {
          enable = true;
          ssh = {
            inherit (cfg) enable port hostKeys;
            # hostKeys = ["/etc/ssh/ssh_host_rsa_key"];
            authorizedKeys = map (k: "command=\"systemctl default\" ${k}") cfg.authorizedKeys;
          };
        };
        systemd.network = {
          enable = true;
          networks."10-${interface}" = {
            matchConfig.Name = interface;
            networkConfig.DHCP = "ipv4";
            # Wait until network interfaces have a routable address
            # https://wiki.archlinux.org/title/Systemd-networkd
            linkConfig.RequiredForOnline = "routable";
          };
        };
      };
    })
  ]);
}
