# Dotfiles Repository

## Project Overview
This repository contains personal configuration files (dotfiles) for a customized Linux desktop environment. It uses **GNU Stow** for managing symlinks to the user's `$HOME` directory. The setup provides a keyboard-centric tiling window manager experience with a consistent visual aesthetic.

## Main Technologies & Tools
*   **Window Manager:** `herbstluftwm` (a manual tiling window manager for X11)
*   **Shell:** `zsh` configured with `oh-my-zsh` and the `powerlevel10k` theme.
*   **Terminal:** `alacritty`
*   **Editor:** `neovim` (custom configuration using `lazy.nvim`, detailed in `.config/nvim/GEMINI.md`)
*   **Status Bar:** `polybar`
*   **Application Launcher:** `rofi`
*   **Theme:** **Catppuccin Mocha** is heavily featured across configurations (Alacritty, Rofi, Polybar, Zathura, and herbstluftwm colors) for system-wide consistency.

## Key Files & Directory Structure
*   **`README.md`**: Contains setup and installation instructions.
*   **`.zshrc`, `.zsh_aliases`, `.p10k.zsh`**: Z shell configurations, including aliases, environment variable exports (for nvm, pyenv, brew), and prompt theming.
*   **`.config/`**: Contains application-specific configurations, including:
    *   **`alacritty/`**: Terminal emulator settings, pointing to Catppuccin theme files.
    *   **`bluetuith/`**: Bluetooth manager TUI configuration.
    *   **`dunst/`**: Notification daemon configuration.
    *   **`herbstluftwm/`**: Configuration for the tiling window manager. The `desktop_autostart` (and related profiles) script defines keyboard shortcuts, window rules, theme colors, and autostarts background services.
    *   **`networkmanager-dmenu/`**: NetworkManager frontend configuration.
    *   **`nvim/`**: Comprehensive modular Neovim configuration.
    *   **`polybar/`**: Contains `config.ini` for defining the status bar layouts and modules, with distinct configurations for different monitor setups (laptop, desktop, mirror).
    *   **`rofi/`**: Application launcher and menu configurations.
    *   **`zathura/`**: PDF reader configuration.

## Usage & Installation
As per the `README.md`, the intended usage is to clone this repository into the `$HOME` directory and use GNU Stow to create the necessary symlinks.

```sh
# Clone to $HOME
git clone git@github.com:flyingpalli/dotfiles.git ~/dotfiles
cd ~/dotfiles

# Create symlinks using GNU Stow
stow .
```

## Development Conventions
*   **Modularity:** Configurations for tools like herbstluftwm, rofi, and polybar are split into separate scripts or profiles (e.g., `desktop_autostart`, `laptop_autostart`) to handle different hardware setups.
*   **Scripting:** Shell scripts are used extensively for autostart logic and custom polybar modules (e.g., in `.config/polybar/scripts/`).
*   **Centralized Keybindings:** The window manager's keybindings are set in the herbstluftwm autostart scripts, using the Super (`Mod4`) key as the primary modifier.
