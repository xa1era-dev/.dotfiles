# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository structure

This is a GNU Stow-managed dotfiles repository. Every top-level directory is a **stow package**, and its contents mirror the home directory structure exactly:

```
{package-name}/{path-relative-to-~}/file
```

For example, `niri/.config/niri/config.kdl` symlinks to `~/.config/niri/config.kdl`.

To apply a package: `stow -d ~/.dotfiles -t ~ <package-name>`  
To remove a package: `stow -d ~/.dotfiles -t ~ -D <package-name>`  
To preview (dry-run): `stow -d ~/.dotfiles -t ~ -n -v <package-name>`

When adding config files for a new application, always create a new top-level directory following the stow convention — never put files directly in the repo root or under an existing unrelated package.

## Current packages

| Package | Manages |
|---------|---------|
| `claude` | Claude Code settings and statusline script |
| `clipse` | Clipboard manager config and theme |
| `hypr` | Hyprland WM config (split across `config/` includes) |
| `mako` | Wayland notification daemon |
| `niri` | Niri compositor (current WM — KDL format) |
| `rofi` | App launcher and power menu |
| `waybar` | Status bar (JSON config + CSS theme) |

## Key details

**Active compositor**: niri (not Hyprland). The `hypr/` package exists but niri is what runs. Niri config uses [KDL format](https://kdl.dev).

**Shell/launcher**: `qs -c noctalia-shell` is the Quickshell instance that powers the desktop shell. It is spawned at niri startup (`spawn-at-startup "qs" "-c" "noctalia-shell"`) and can be reloaded with `Mod+Shift+O`.

**niri config split**: `niri/.config/niri/config.kdl` is the main config; `noctalia.kdl` in the same directory is included at the bottom for noctalia-shell-specific window rules.

**waybar**: Two configs exist — `config` (main bar) and `config-dock`. Started via `start_waybars` script. Modules in `modules/` include Python mediaplayer script, weather, storage, and power menu scripts.

**hyprland config split**: Main `hyprland.conf` sources separate files from `config/` (autostart, keybinds, monitor, variables, windowrules, colors, environment).
