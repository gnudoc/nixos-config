# NixOS Configuration

This repo contains a unified, declarative system config using [NixOS](https://nixos.org/) flakes and [Home Manager](https://github.com/nix-community/home-manager).

## Hosts
Currently, this flake provisions two machines:
* **`sure`**: Intel/Nvidia hybrid laptop configured with PRIME offloading (getting deprecated; I've not enabled mango and plasma on it)
* **`galvorn`**: StarLabs Starfighter laptop

## Tech Stack & Environment
The environment is designed around a keyboard-driven Wayland workflow:
* **Login**: greetd & tuigreet
* **Sessions**: Sway on every host as a fallback. mango and plasma on hosts with `my.desktop.*.enable` (currently only galvorn, later also the desktop)
* **Desktop shell**: Dux shell - bar, launcher, notifications, lock screen, idle, wallpaper, polkit agent
* **Terminal**: Foot (as a fallback to emacs' ghostel)
* **Editor**: Emacs (pgtk/Wayland) + Vim as a fallback + nano as a fallback to the fallback!
* **Shell**: Zsh lightly customized with Starship and direnv
* **Browsers**: Chromium & Firefox
* **Theming**: Tokyo Night colour palette in sway, dux and kde. Mango uses its own colours for now but can easily be converted to tokyo night as well. tuigreet uses 16 colours only, so keep it simple.

## Repository Structure
* `flake.nix`: the inputs, and one NixOS system per directory under `hosts/`
* `hosts/<name>`: what is specific to one machine: hardware, state version, per-host services
* `common/system/`: NixOS modules shared by every host (boot, networking, users, backup, Nix settings, login, sessions and dux)
* `common/home.nix`: root of the Home Manager config, which is the rest of `common/`:
  * `apps/`: Major user-space applications (Emacs, browsers, terminal)
  * `cli/`: Shell environments, git, and command-line utilities
  * `desktop/`: Sway and mango config, plasma and dux dotfiles, GTK settings
  * `security/`: GPG and SSH config
* `secrets/`: Age-encrypted secrets (Wifi, eduroam, SSH, authinfo)

Values that more than one module needs are declared as options rather than passed around as function arguments: `my.user` (`common/system/users.nix`), `my.backup.*` (`common/system/backup.nix`) and `my.desktop.{mango,plasma}.enable` (`common/system/mango.nix`, `common/system/plasma.nix`). Home Manager modules read NixOS options through `osConfig`.

`nix fmt` formats the whole repo.

## One-time settings on a new machine

Dux and Plasma keep most settings in files they rewrite themselves (`~/.config/dms`, `~/.config/kdeglobals`...), which the backup covers but the repo ignores. So things to imperatively set once on a new machine:
* Dux settings (Super+,): "Theme & Colors" > Custom > `~/.config/dms/themes/tokyoNightNix/theme.json`; Wallpaper > cycle `~/.local/share/wallpapers/`; Lock Screen > "Power off displays on lock"; Plugins > enable "Backup status" and add it to the bar
* Plasma settings: Colors > "Tokyo Night (theme.nix)"; shortcuts for emacs frames (`emacs-term`, `emacs-dired`, `emacs-magit`, `emacs-scratch`)

## Secrets & Local Config

I'm using `agenix` for secrets such as wifi credentials, my .authinfo file, SSH config.
Adding or editing secrets involves:
* add a rule to `secrets/secrets.nix` eg "top_secret.age".publicKeys = [key1 key2];
* `cd secrets && agenix -e top_secret.age` - paste the config file to be secret-ised
* declare it in the module that uses it eg `age.secrets.top_secret.file = ../../secrets/top_secret.age`
* refer to the decrypted file by option, never by typing `/run/agenix/...`: `config.age.secrets.top_secret.path` in a NixOS module, `osConfig.age.secrets.top_secret.path` in a Home Manager one
* done

A new machine needs its host key (`/etc/ssh/ssh_host_ed25519_key.pub`) added to `secrets/secrets.nix`, followed by `agenix --rekey`, before it can decrypt anything.

## Backups & Storage

The systems utilize `btrfs` with subvolumes `@`, `@home`, `@nix`. Most of $HOME and specifically defined critical configs are automatically sync'd to a server via `rsync` using a systemd timer, on hosts that set `my.backup.enable = true`.

I wonder whether I should be using disko to declare the disk partitions and subvolumes?
