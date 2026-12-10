# dotfiles

My Linux (Fedora + Hyprland) configuration, organised as [GNU Stow](https://www.gnu.org/software/stow/) packages.
Each top-level directory is a package that mirrors `$HOME`.

| Package     | What it contains                                                        |
|-------------|-------------------------------------------------------------------------|
| `bash`      | `.bashrc`, `.bash_profile`, `.bash_logout` (oh-my-posh Catppuccin Frappé, SDKMAN) |
| `tmux`      | `.tmux.conf` (plugins via TPM)                                          |
| `nvim`      | LazyVim-based Neovim config (Java/Spring, Claude Code integration)      |
| `prettier-java` | Changed-lines-only Java formatter used by nvim on save              |
| `hypr`      | Hyprland (`hyprland.lua`) and hyprpaper                                 |
| `waybar`    | Waybar config, style, and a Claude usage module script                 |
| `claude`    | Claude Code `settings.json` and status line script                      |
| `git`       | `.gitconfig` and global gitignore                                       |
| `gh`        | GitHub CLI `config.yml` (no auth tokens)                                |
| `ulauncher` | Ulauncher settings and autostart entry                                  |

## Install

```bash
sudo dnf install stow            # or your distro's equivalent
git clone https://github.com/GrigoAleex/dotfiles.git ~/dotfiles
cd ~/dotfiles
stow bash tmux nvim prettier-java hypr waybar claude git gh ulauncher   # or pick only some
```

Stow refuses to overwrite existing files. Back up or remove the originals first,
or use `stow --adopt <pkg>` to pull the existing files into the repo (then review with `git diff`).

To remove the symlinks: `stow -D <pkg>`.

## Post-install

- **tmux**: install [TPM](https://github.com/tmux-plugins/tpm)
  (`git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm`), then press `prefix + I`.
- **nvim**: open Neovim, and lazy.nvim installs plugins pinned in `lazy-lock.json`.
  Java needs a JDK 25 under SDKMAN for jdtls, and the `prettier-java` package.
- **prettier-java**: `cd ~/.local/share/prettier-java && npm ci` (needs Node).
- **bash**: requires [oh-my-posh](https://ohmyposh.dev/) and optionally [SDKMAN](https://sdkman.io/).
- **waybar**: `scripts/claude-usage.py` reads the Claude Code OAuth token from
  `~/.claude/.credentials.json` at runtime. Log in to Claude Code first.
- **claude** status line uses `jq`.
- **hypr**: `hyprpaper.conf` points to a wallpaper in `~/Pictures/Wallpapers/`, which isn't included in this repo.
- **gh**: run `gh auth login`. Credentials (`hosts.yml`) are intentionally not tracked.

## Not tracked

Secrets and machine state: `~/.claude/.credentials.json`, `~/.claude.json`, `~/.config/gh/hosts.yml`,
`~/.ssh`, Claude session/history data, `monitors.xml`.
