{
  self,
  domain,
  osConfig,
  pkgs,
  ...
}: let
  powerMenu = pkgs.writeShellScript "wofi-power" ''
    choice=$(printf "Suspend\nLogout\nReboot\nShutdown\n" | ${pkgs.wofi}/bin/wofi --dmenu --prompt "Power" --width 220 --height 210)
    case "$choice" in
      Suspend)  exec ${pkgs.systemd}/bin/systemctl suspend ;;
      Logout)   exec ${pkgs.hyprland}/bin/hyprctl dispatch exit ;;
      Reboot)   exec ${pkgs.systemd}/bin/systemctl reboot ;;
      Shutdown) exec ${pkgs.systemd}/bin/systemctl poweroff ;;
    esac
  '';
in {
  config = self.lib.mkIf (osConfig.${domain}.workstation.enable) {
    programs.waybar = {
      enable = true;
      systemd.enable = true;
      style = ''
        * {
          font-family: "FiraCode Nerd Font", "Font Awesome 6 Free", "Noto Sans", sans-serif;
          font-size: 13px;
          min-height: 0;
        }
        window#waybar {
          background-color: rgba(26, 27, 38, 0.9);
          color: #c0caf5;
          border-bottom: 2px solid rgba(122, 162, 247, 0.4);
        }
        #workspaces button {
          padding: 0 8px;
          color: #7aa2f7;
          background: transparent;
          border-radius: 6px;
        }
        #workspaces button.active {
          color: #1a1b26;
          background-color: #7aa2f7;
        }
        #workspaces button.urgent {
          background-color: #f7768e;
          color: #1a1b26;
        }
        #clock, #battery, #cpu, #memory, #temperature, #backlight, #network, #pulseaudio, #tray, #custom-powermenu {
          padding: 0 10px;
          margin: 4px 2px;
          border-radius: 6px;
          background-color: rgba(41, 46, 66, 0.85);
          color: #c0caf5;
        }
        #battery.warning {
          color: #e0af68;
        }
        #battery.critical {
          color: #f7768e;
        }
        #network.disconnected {
          color: #f7768e;
        }
        #custom-powermenu {
          color: #f7768e;
          padding: 0 12px;
        }
      '';
      settings.topBar = {
        layer = "top";
        position = "top";
        height = 38;
        modules-left = ["hyprland/workspaces" "hyprland/window"];
        modules-center = ["clock"];
        modules-right = ["tray" "pulseaudio" "backlight" "temperature" "cpu" "memory" "battery" "network" "custom/powermenu"];
        "hyprland/workspaces" = {
          disable-scroll = true;
          all-outputs = false;
          disable-markup = false;
          format = "{icon}";
          format-icons = {
            "1" = "1 ";
            "2" = "2 ";
            "3" = "3 ";
            "4" = "4 ";
            "5" = "5 ";
            "6" = "6 ";
            "7" = "7 ";
            "8" = "8 ";
            "9" = "9 ";
            "10" = "0 ";
          };
        };
        tray = {
          icon-size = 18;
          spacing = 8;
        };
        "hyprland/window" = {
          max-length = 60;
          tooltip = false;
        };
        clock = {
          format = "{:%a %d %b - %H:%M}";
          tooltip-format = "<tt><small>{calendar}</small></tt>";
        };
        cpu = {
          interval = 5;
          format = " {}%";
          max-length = 10;
        };
        memory = {
          interval = 15;
          format = " {used:0.1f}G/{total:0.1f}G";
          tooltip = false;
        };
        "custom/powermenu" = {
          format = "";
          tooltip = true;
          tooltip-format = "Power menu";
          on-click = "${powerMenu}";
        };
        battery = {
          format = "{icon} {capacity}%{time}";
          format-icons = ["" "" "" "" ""];
          format-time = " ({H}h{M}m)";
          format-charging = " {icon} {capacity}%{time}";
          format-full = " {icon} Charged";
          interval = 15;
          states = {
            warning = 25;
            critical = 10;
          };
          tooltip = true;
        };
        network = {
          format = "{icon}";
          format-alt = " {ipaddr}/{cidr}";
          format-alt-click = "click-left";
          format-wifi = " {essid} ({signalStrength}%)";
          format-ethernet = " {ifname}";
          format-disconnected = "⚠ Disconnected";
          tooltip = true;
          tooltip-format-wifi = "{essid} ({signalStrength}%)\n{ipaddr}/{cidr}\nRight-click to edit connections";
          tooltip-format-ethernet = "{ifname}: {ipaddr}/{cidr}\nRight-click to edit connections";
          tooltip-format-disconnected = "Disconnected\nRight-click to configure Wi-Fi";
          on-click-right = "nm-connection-editor";
        };
        pulseaudio = {
          format = "{icon} {volume}%";
          format-muted = " muted";
          format-icons = {
            phone = [" " " " " " " "];
            default = ["" "" "" ""];
          };
          scroll-step = 2;
          on-click = "pavucontrol";
          tooltip = false;
        };
        backlight = {
          format = "{icon} {percent}%";
          format-alt = "{icon}";
          format-alt-click = "click-left";
          format-icons = ["" ""];
          on-scroll-up = "brightnessctl s +5%";
          on-scroll-down = "brightnessctl s 5%-";
        };
        temperature = {
          hwmon-path-abs = "/sys/devices/platform/coretemp.0/hwmon";
          input-filename = "temp1_input";
          critical-threshold = 75;
          interval = 5;
          format = "{icon} {temperatureC}°";
          tooltip = false;
          format-icons = [
            ""
            ""
            ""
            ""
            ""
          ];
        };
      };
    };
  };
}
