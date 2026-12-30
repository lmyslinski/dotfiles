# macOS dotfiles

Chezmoi manages Zsh, Starship, Ghostty, Herdr, Zed and a minimal LazyVim setup.
The Brewfile installs the command-line tools, Ghostty and Fira Code Nerd Font.

## Set up a fresh Apple silicon Mac

Install the Xcode Command Line Tools with `xcode-select --install`, then install
[Homebrew](https://brew.sh/). Make sure your GitHub SSH key can access this
repository. In Zsh, run the following once on a Mac with no existing chezmoi config.

```sh
eval "$(/opt/homebrew/bin/brew shellenv)"
brew install chezmoi
git clone git@github.com:lmyslinski/dotfiles.git "$HOME/Dev/priv/dotfiles"
mkdir -p "$HOME/.config/chezmoi"
printf 'sourceDir = "%s"\n' "$HOME/Dev/priv/dotfiles" > "$HOME/.config/chezmoi/chezmoi.toml"
chezmoi diff
chezmoi apply
chezmoi verify
exec zsh -l
```

Open `nvim` with internet access and let LazyVim finish installing plugins
and tools. Check progress with `:Lazy` and `:Mason`.

## Maintain the setup

Edit files in `$(chezmoi source-path)`. Review `chezmoi diff`, then run
`chezmoi apply`. Changes to the Brewfile trigger `brew bundle --no-upgrade`.
Removing an entry leaves the installed package in place.

Keep machine-specific shell settings in `~/.zshrc.local`, outside the repository.

## Herdr tab titles

New interactive Zsh panes label unnamed tabs with the directory at the prompt
and the executable while a command runs. For npm, pnpm, yarn and bun, the
label includes the script name. Rename a tab manually to keep a fixed label.
Clear the name to resume automatic updates. Herdr displays unnamed tabs
by their position within a workspace. A numeric name matching that position
also counts as unnamed. Use a nonnumeric name to pin a tab.

For direct `claude` and `codex` commands, a temporary Python listener mirrors
Herdr's spinner-free terminal title until the prompt returns. Herdr 0.9.5
supports `pane.updated` via its socket but rejects it in plugin manifests.
The listener uses no transcripts or model calls. It needs Python 3 and the
Zsh hooks use jq.

On a new machine, run `herdr integration install claude` and
`herdr integration install codex` for agent state reporting. Title mirroring
works independently. Leave Claude's terminal titles enabled and add
`terminal_title = ["thread-name"]` under `[tui]` in `~/.codex/config.toml`.
The title only changes when the agent supplies a new one.

## Sync Zed between Macs

The repository tracks `~/.config/zed/settings.json`, `keymap.json` and
`tasks.json`. Backups, credentials and installed extension files are not tracked.
The settings include the Office SSH connection; it assumes the `lm-office` host
is configured separately in each Mac's SSH config.

After changing settings in Zed, copy the changes into chezmoi and push them:

```sh
chezmoi re-add ~/.config/zed/settings.json ~/.config/zed/keymap.json ~/.config/zed/tasks.json
cd "$(chezmoi source-path)"
git diff -- dot_config/zed
git add dot_config/zed
git commit -m "Update Zed configuration"
git push
```

On the other Mac, review local differences before pulling and applying:

```sh
chezmoi diff
chezmoi update
```

Preserve any local edits you want to keep before updating. Sync is manual;
changes made in Zed are captured by `chezmoi re-add`, not automatically.
