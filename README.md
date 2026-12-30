# LiquidNix Artix/Dinit Port

# LiquidNix Artix/Dinit Port

LiquidNix is a macOS-inspired desktop for Hyprland. This repository ports it to Artix Linux with dinit, including the Hyprland plugin, desktop session services, installer, and package build.

This is an early port. Make a snapshot or backup before installing because the installer runs a full `pacman -Syu`.


## Quick start

Clone the port and preview the installation as your normal user:

```bash
git clone https://github.com/llm-account911/liquidnix-artix-repo.git
cd liquidnix-artix-repo
bash install.sh --dry-run --login keep --network keep --nvidia keep --apps no --macos no
```

Review the package and service changes. If they are acceptable, run the installation without `--dry-run`:

```bash
bash install.sh --login keep --network keep --nvidia keep --apps no --macos no
```

These options keep your existing login screen, network service, and graphics driver, and skip the optional apps and Apple files. After installation, reboot and choose **LiquidNix** in the login screen's session list. Your Plasma session remains available.

## Hyprland source builds

The Hyprland plugin must be built against the development headers of the Hyprland version installed on the computer. Do not mix headers or libraries from different Hyprland releases. If the Hyprland version changes, rebuild the plugin with `liquidnix plugin`.

For a matching source-build procedure, see the [Hyprland from source on Artix](https://github.com/llm-account911/hyprland-from-source) repository.

## Remove or roll back

Preview removal first:

```bash
./installer/liquidnix uninstall --dry-run
```

To remove the installation and restore the services recorded by the installer:

```bash
./installer/liquidnix uninstall
```

Your settings in `~/.config/liquidnix` and `~/.local/state/liquidnix` are kept. If the desktop does not start, use **Ctrl+Alt+F3**, log in, and run the uninstall command from this cloned repository.

## Documentation

- [PORTING.md](PORTING.md) — porting details and runtime prerequisites

## Included

- Hyprland plugin with glass effects and window decorations
- LiquidNix shell, panels, dock, wallpaper, lock, and login components
- dinit system and user service files
- Artix installer with dry-run and uninstall support
- Hyprland launcher for `/usr/local` and `/usr/bin` installations

## Requirements

- Artix Linux on x86_64 with dinit
- Internet access and `sudo`
- Hyprland development headers matching the Hyprland version on the machine

