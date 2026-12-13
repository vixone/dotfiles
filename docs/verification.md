# Dotfiles verification

Run from the chezmoi source root:

```sh
bash -n bootstrap.sh
bash -n run_once_install-packages.sh
bash docs/tests/bootstrap.sh
lua docs/tests/pi-finder-links.lua
```

The bootstrap test uses temporary stand-ins for Node, npm and Pi. It does not install software or read active Pi settings. The Finder link test stubs WezTerm and does not open files.

Use `chezmoi managed --path-style source-relative` to review the source files chezmoi manages. It should not list `bootstrap.sh`, `Brewfile` or `docs/`. This listing does not apply dotfiles or run install hooks.

Test mission-stack and OpenRig in their own checkouts.
