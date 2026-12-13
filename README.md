# macOS terminal setup

Zsh, Git and uv for Ghostty. Install Ghostty separately and leave its default shell set to Zsh. No GUI apps or system preferences are managed here.

## Fresh Mac

1. Run `xcode-select --install` in Terminal and finish the installer if prompted.
2. Install [Homebrew](https://brew.sh/) and follow its shell setup instructions.
3. Run the following in Terminal.

```sh
git clone https://github.com/akarimbux/dotfiles.git ~/.dotfiles
~/.dotfiles/install.sh --with-tools
exec zsh
```

Use macOS’s Zsh and the Git supplied by Command Line Tools. The [Brewfile](Brewfile) requests four tools — uv, gh, ripgrep and fd. No shell plugins are loaded.

- The prompt shows the branch. Run `git st` to see changed files.

- Use `gh auth login` to connect GitHub on this Mac.
- Search file contents with `rg` and filenames with `fd`.
- Use `uv run` in Python projects or `venv 3.12` to create and activate a local environment. An existing environment is reused.

## Optional Cursor extensions

With Cursor already installed and its `cursor` shell command enabled, run these separately.

```sh
cursor --install-extension ms-python.python
cursor --install-extension charliermarsh.ruff
```

## Config only

Run `~/.dotfiles/install.sh` to link these files without installing software.

| Shared file | Default location |
| --- | --- |
| `configs/.zshrc` | `~/.zshrc` |
| `configs/gitconfig` | `~/.config/git/config` |
| `configs/uv.toml` | `~/.config/uv/uv.toml` |

The installer respects `ZDOTDIR` and `XDG_CONFIG_HOME`. Existing files and unrelated symlinks move to `.backup`, then `.backup.1`, and so on. To undo a link, unlink it and move the saved file back. Edits through the links change this checkout.

Keep secrets and machine-specific shell settings in `~/.zshrc.local`. Set your Git name and email with `git config --global` on each Mac. They stay in `~/.gitconfig`.

## Verify

Run `~/.dotfiles/check.sh` to test repeat installs, backups, Git settings and Zsh completion in a temporary home. Check packages with `brew bundle check --file="$HOME/.dotfiles/Brewfile" --no-upgrade`.
