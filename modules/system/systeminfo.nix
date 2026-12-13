{
  settings,
  config,
  pkgs,
  ...
}:
{

  environment.systemPackages = with pkgs; [
    # Free software that gathers information on CPU, motherboard and more.
    cpu-x

    # Tools for reading hardware sensors.
    lm_sensors

    # Tools for monitoring the health of hard drives.
    smartmontools

    # Monitor your CPU, Memory, Disk, Network and GPU usage graphically.
    mission-center

    # Mersenne prime search / System stability tester (torture).
    # mprime

    # Vulkan tools and utilties.
    vulkan-tools

    # Collection of demos and test programs for OpenGL and Mesa.
    mesa-demos

    # Provide detailed information on the hardware configuration of the machine.
    lshw
  ];

  # Fastfetch, like Neofetch, but in C, much faster, and actually maintained.
  home-manager.users.${settings.user.username}.programs.fastfetch = {
    # Whether to enable fastfetch.
    enable = true;

    # Configuration written to $XDG_CONFIG_HOME/fastfetch/config.jsonc.
    settings = {
      "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";
      logo = "none";
      modules = [
        "break"
        {
          type = "custom";
          key = "  Central processing unit";
          keyColor = "Cyan";
        }
        {
          type = "cpu";
          key = "Model";
          keyColor = "Magenta";
          format = "{1}";
        }
        {
          type = "cpu";
          key = "Cores";
          format = "{3} cores and {4} threads at {7}";
        }
        "break"
        {
          type = "custom";
          key = "  Graphics processing unit";
        }
        {
          type = "gpu";
          key = "Model";
          keyColor = "Magenta";
          format = "  {1} {2}";
        }
        {
          type = "gpu";
          key = "Drivers";
          format = "{3}";
        }
        "break"
        {
          type = "custom";
          key = "  Random access memory";
        }
        {
          type = "memory";
          key = "Total physical memory";
          keyColor = "Magenta";
          format = "{2}";
        }
        {
          type = "memory";
          key = "Used physical memory";
          format = " {1} ({3})";
        }
        "break"
        {
          type = "custom";
          key = ''  Virtual "swap" memory'';
        }
        {
          type = "swap";
          key = "Total swap";
          keyColor = "Magenta";
          format = "{2}";
        }
        {
          type = "swap";
          key = "Used swap";
          format = " {1} ({3})";
        }
        "break"
        {
          type = "custom";
          key = "󰢮  Hardware and firmware";
        }
        {
          type = "host";
          key = "Hardware Vendor";
          keyColor = "Magenta";
          format = "{5}";
        }
        {
          type = "host";
          key = "Hardware Model";
          format = "{2}";
        }
        {
          type = "host";
          key = "Hardware Version";
          format = "{3}";
        }
        {
          type = "bios";
          key = "Firmware Version";
          keyColor = "Magenta";
          format = "{4}";
        }
        {
          type = "command";
          shell = "${pkgs.python3}/bin/python3";
          param = "-c";
          text = ''
            from datetime import date
            from pathlib import Path

            month, day, year = map(int, Path("/sys/class/dmi/id/bios_date").read_text().strip().split("/"))
            print(date(year, month, day).strftime("%a %Y-%m-%d"))
          '';
          key = "Firmware Date";
          format = "{result}";
        }
        {
          type = "command";
          shell = "${pkgs.python3}/bin/python3";
          param = "-c";
          text = ''
            from calendar import monthrange
            from datetime import date
            from pathlib import Path

            month, day, year = map(int, Path("/sys/class/dmi/id/bios_date").read_text().strip().split("/"))
            firmware_date = date(year, month, day)
            today = date.today()
            years = today.year - firmware_date.year
            anniversary_day = min(firmware_date.day, monthrange(firmware_date.year + years, firmware_date.month)[1])
            anniversary = date(firmware_date.year + years, firmware_date.month, anniversary_day)
            if anniversary > today:
                years -= 1
                anniversary_day = min(firmware_date.day, monthrange(firmware_date.year + years, firmware_date.month)[1])
                anniversary = date(firmware_date.year + years, firmware_date.month, anniversary_day)

            months = 0
            cursor = anniversary
            while months < 11:
                next_month = cursor.month % 12 + 1
                next_year = cursor.year + (cursor.month == 12)
                next_day = min(firmware_date.day, monthrange(next_year, next_month)[1])
                next_date = date(next_year, next_month, next_day)
                if next_date > today:
                    break
                cursor = next_date
                months += 1

            weeks, days = divmod((today - cursor).days, 7)
            print(f"{years}y {months}month {weeks}w {days}d")
          '';
          key = "Firmware Age";
          keyColor = "Magenta";
          format = "{result}";
        }
        "break"
        {
          type = "custom";
          key = "  Attached storage";
        }
        {
          type = "disk";
          key = "Storage";
          keyColor = "Magenta";
          format = "[{10}] = {1} / {2} [{3}]";
        }
        "break"
        {
          type = "custom";
          key = "  Attached displays";
        }
        {
          type = "display";
          key = "Dipslay";
          keyColor = "Magenta";
          format = "[{6}] = 󰨤  {1}×{2}@{3}Hz, 󰲏  {4}×{5} 󰑵  {8}°";
        }
        "break"
        {
          type = "custom";
          key = "  Attached batteries";
        }
        {
          type = "battery";
          key = "Battery";
          keyColor = "Magenta";
          format = "{1} {2} ({3}), {4} {5} {6} {7}";
        }
        "break"
        "break"
        {
          type = "custom";
          key = "  User & host";
        }
        {
          type = "title";
          key = "  Username";
          keyColor = "Magenta";
          format = "  {1}";
        }
        {
          type = "shell";
          key = "  User shell";
          keyColor = "Magenta";
          format = "{6}";
        }
        {
          type = "title";
          key = "  Host name";
          keyColor = "Magenta";
          format = " {2}";
        }
        {
          type = "localip";
          key = "  Local IPv4";
          keyColor = "Magenta";
          format = "{1} ({4})";
        }
        "break"
        {
          type = "custom";
          key = "  System";
        }
        {
          type = "os";
          key = "  Operating system";
          keyColor = "Magenta";
          format = "{3}";
        }
        {
          type = "kernel";
          key = "  Linux kernel";
          keyColor = "Magenta";
          format = "    {1} {2}";
        }
        {
          type = "uptime";
          key = "  System uptime";
          keyColor = "Magenta";
          format = "   {1}d {2}h {3}m {4}s";
        }
        "break"
        {
          type = "custom";
          key = "  Environment";
        }
        {
          type = "wm";
          key = "  Wayland compositor";
          keyColor = "Magenta";
          format = "{2}";
        }
        {
          type = "terminal";
          key = "  Terminal emulator";
          keyColor = "Magenta";
          format = " {1}";
        }
        {
          type = "terminalfont";
          key = "  Terminal font";
          keyColor = "Magenta";
          format = "     {1}";
        }
        "break"
        {
          type = "custom";
          key = "  Theming";
        }
        {
          type = "font";
          key = "  Program font";
          keyColor = "Magenta";
          format = " {2}";
        }
        {
          type = "theme";
          key = "  Program theme";
          keyColor = "Magenta";
          format = "{1}";
        }
        {
          type = "icons";
          key = "  Icons theme";
          keyColor = "Magenta";
          format = "  {1}";
        }
        {
          type = "cursor";
          key = "  Cursor theme";
          keyColor = "Magenta";
          format = " {1}";
        }
        "break"
      ];
    };
  };

}
