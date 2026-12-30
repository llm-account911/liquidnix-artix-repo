# LiquidNix Artix/Dinit Port

Port of LiquidNix from systemd to Artix Linux with dinit.

## Completed

- Ported the Hyprland plugin to the current Hyprland C++ APIs.
- Converted the login and user-session services to dinit service descriptions.
- Replaced session startup with `dinitctl --user`, including session environment propagation and user-manager startup when needed.
- Moved service installation to Artix's `/etc/dinit.d` and `/etc/dinit.d/user` paths.
- Replaced installer service management with dinit offline enable/disable operations.
- Made the download and update paths overlay the ported source before packaging.
- Added a Hyprland launcher that uses absolute `/usr/local` or `/usr/bin` paths and disables the Nix probe.
- Added direct Unix-socket support to `liquidnix-hold` and restart-after-handoff behavior.

## Runtime prerequisites

- Artix with dinit and `dinitctl`.
- `greetd` and a `greeter` user for the LiquidNix login screen.
- `loginctl`/elogind for suspend, hibernate, and session power actions.
- The normal LiquidNix build dependencies, including Rust and the Hyprland development libraries.

The plain Hyprland session does not start the LiquidNix panel or shell. Install and select the LiquidNix session for the full desktop.

## Verification

- Shell and installer syntax checks.
- Mocked `dinitctl` session-startup test.
- DESTDIR installation test, including checks for dinit paths and absence of systemd files.
- `liquidnix-hold` C build.
- `git diff --check`.

A full Rust build was not possible in the sandbox because crates.io access failed and the local Cargo cache was empty. Runtime testing on the Artix VM is still required.
