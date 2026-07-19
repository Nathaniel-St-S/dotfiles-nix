# My Setup :]

## Screenshots

### Desktop
![Desktop](pics/desktop.png)

### Eww Bar & Dashboard
![Eww Bar & Dashboard](pics/eww_bar_dashboard.png)

### Eww Quick Panel
![Quick Panel](pics/quickpanel.png)

## Table of Contents
- [Screenshots](#screenshots)
- [Applications](#applications)
- [Installation](#installation)
- [Configuration](#configuration)
- [Usage](#usage)

## Applications
I use these apps

### Core
- **Shell**: zsh (nushell for interactive)
- **Terminal**: kitty
- **Editor**: neovim
- **WM**: niri

### Desktop Environment
- **Bar and Dashboard**: eww
- **Lock Screen**: hyprlock
- **Idle Daemon**: hypridle
- **Notifications**: swaync
- **Display Manager**: sddm
- **Wallpaper**: waypaper + awww
- **Theming**: pywal

### Apps
- **Browser**: zen

### System
- **Keyboard Remapping**: keyd
- **Power Management**: autocpu-freq

---

## Installation

### **Warning**
**A lot of this is highly personalized. Do not just clone and install blindly.** \
**I heavily depend on some private repos, and you WILL be locked out of your system if you use my configs as is.**\
**I HIGHLY encourage you to set up your own repo for passwords and sudo privileges, and to test thoroughly before a permanent install.**
**I Also make use of an impermanent system. If you do not know what that is, or it is not something you wish to use, do not import the impermanence flake in your host's module.**


If you're using nixos you already know what to do

### Fresh Install

1. **Clone the repository**
```bash
git clone https://github.com/Nathaniel-St-S/dotfiles.git ~/dotfiles
```

2. **Apply the configuration** (replace `<hostname>` with `kinixys`, `sinixt` or whatever host you make)
```bash
sudo nixos-rebuild switch --flake ~/dotfiles#<hostname>
```

3. **Reboot**

### Adding a New Host

The flake uses [import tree](https://github.com/vic/import-tree) to import all `*.nix` files under `modules/`.
Prefix a file with `_` if you don't want it to be imported.

1. Generate hardware config on the target machine and wrap it in the flake module format:
```nix
# modules/hosts/<hostname>/hardware.nix
{ ... }:
{
  flake.hardware.<hostname> =
    { config, lib, pkgs, modulesPath, ... }:
    {
      imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];
      # paste the output of: sudo nixos-generate-config --show-hardware-config
    };
}
```

2. Create `modules/hosts/<hostname>/<hostname>.nix`:
```nix
{ inputs, self, ... }:
let
  m = self.modules;
  p = self.profiles;
in
{
  flake.nixosConfigurations.<hostname> = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs self; };
    modules = [
      self.hardware.<hostname>
      p.nixosCore
      p.shell
      p.bin
      p.graphical
      p.homeManagerCore
      m.zram # If you prefer to have zram swap on your systems
      (
        { config, ... }:
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = { inherit inputs; };
            sharedModules = [
              inputs.nix-index-database.homeModules.nix-index
            ];
            users.${username} = {
              home.username = config.my.username;
              home.homeDirectory = "/home/${config.my.username}";
              home.stateVersion = "25.11"; # Or whatever version your Nix is on
              programs.home-manager.enable = true;
            };
          };
        }
      )
      {
        networking.hostName = "<hostname>";
        my.username = "<username>";
        system.stateVersion = "25.11"; # Update here as well
      }
    ];
  };
}
```

---

## Configuration

### Initial Setup

**Set wallpaper & generate colorscheme**
```bash
waypaper
# This opens the waypaper GUI
# On first launch, run generate-colors or random-wallpaper manually to apply the theme:
# I have a repo of all my wallpapers at https://github.com/Nathaniel-St-S/backgrounds
generate-colors || random-wallpaper
```

### Customization

#### Keyboard Remapping
Managed via `keyd`:
- CapsLock → Escape (tap) / Control (hold)
- Tab → Meta (hold) / Tab (tap)
- Meta+Alt+R/S/P → reboot / suspend / poweroff
- Escape → grave (`)
- Shift+Escape → tilde (~)

#### Theming
Wallpaper changes automatically update all application themes via `generate-colors`, which:
1. Runs pywal to generate a colorscheme from the wallpaper
2. Updates colors for eww, niri borders, and kitty
3. Reloads eww styles and niri config

---

## Usage

### Rebuilding
```bash
# Rebuild and switch
switch

# Build without switching
build

# Test without making it the default boot entry
test

# Roll back to the previous generation
rollback
```

### Maintenance
```bash
# Garbage collect (keeps last 7 days / 3 generations)
gcollect

# Garbage collect (removes all old generations)
gcollectd

# Update flake inputs
flakeup
```

### Theming
```bash
# Use wallpaper picker
waypaper

# Manually regenerate colors from the current wallpaper
generate-colors

# Choose a random wallpaper and apply its theme
# There is a Niri keybind for this, Mod+Alt+w
random-wallpaper
```
