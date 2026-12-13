# Personal dotfiles

Chezmoi manages my shell, terminal, editor and file manager settings. It also installs the scripts and templates for my Obsidian workflow. Daily notes and the generated `Unchecked-Ideas.md` stay local.

Yazi uses the customized `dot_config/yazi/theme.toml` and the Mocha syntax theme in `catppuccin-bat/`. The upstream theme repository is not required. See the [Catppuccin license](docs/LICENSE-catppuccin).

## Dotfiles

Install chezmoi, then review the changes before applying:

```sh
chezmoi init vixone
chezmoi diff
chezmoi apply
```

The first apply on macOS installs Brewfile packages and optional shell tooling. Review the run scripts first. Linux skips the macOS install hooks. Keep secrets in untracked machine-local files such as `~/.zshrc.local`, never in this repository.

## Optional Pi setup

With Node 26+ and npm installed, run these commands from the dotfiles checkout:

```sh
./bootstrap.sh --check
./bootstrap.sh
```

The bootstrap installs Pi 1.5.2 only if `pi` is absent. It does not upgrade Pi, apply dotfiles or register any Pi packages. Configure your provider and model with Pi's `/login` and `/model`. Chezmoi excludes `bootstrap.sh` from the managed files.

Install [Mission Stack](https://github.com/vixone/mission-stack) and [Pi Toolkit](https://github.com/vixone/pi-toolkit) separately. Keep project checkouts outside the chezmoi source directory.
