# macOS dotfiles

Chezmoi manages Zsh, Starship, Ghostty, Herdr and a minimal LazyVim setup.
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

Edit files in `~/Dev/priv/dotfiles`. Review `chezmoi diff`, then run
`chezmoi apply`. Changes to the Brewfile trigger `brew bundle --no-upgrade`.
Removing an entry leaves the installed package in place.

Keep machine-specific shell settings in `~/.zshrc.local`, outside the repository.
