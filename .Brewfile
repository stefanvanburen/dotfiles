# The base of my macOS environment, installed by `just brew-bundle`.

brew "direnv" # per-directory environments, hooked in fish, configured in ~/.config/direnv/direnv.toml
brew "duti" # default apps, for `just macos-default-apps`
brew "fd" # file finder, for fzf in fish
brew "ffmpeg" # audio extraction, for yt-dlp in overcast_add
brew "fish" # login shell
brew "fnlfmt" # Fennel formatter, for prek and nvim
brew "fzf" # fuzzy finder, hooked in fish
brew "gh" # GitHub CLI, also git's credential helper, configured in ~/.config/gh/config.yml
brew "git" # VCS, configured in ~/.config/git/config and ~/.config/git/ignore
brew "go" # for `just go-tools`
brew "jo" # JSON writer, for feedbin_add and feedbin_tag
brew "jq" # JSON reader, for feedbin_mute and feedbin_tag
brew "jump" # directory jumper, bound to `z` in fish
brew "just" # command runner, abbreviated to `j` in fish
brew "neovim" # $EDITOR
brew "newsboat" # RSS reader, configured in ~/.config/newsboat/config
brew "prek" # git hook runner, configured in ~/prek.toml
brew "ripgrep" # search, also nvim's grepprg, configured in ~/.config/ripgreprc
brew "rumdl" # Markdown linter, for prek and nvim, configured in ~/.rumdl.toml
brew "termaid" # Mermaid in the terminal, for Claude Code (~/.claude/CLAUDE.md)
brew "tree-sitter-cli" # builds parsers, for nvim-treesitter
brew "uv" # Python tools, and the `uv run` scripts in ~/.local/bin
brew "yt-dlp" # podcast/video downloader, for overcast_add

uv "ruff" # Python linter and formatter, for prek
uv "ty" # Python type checker, for prek

cask "rex-app" # terminal, configured in ~/.config/rex/init.lua

# [homebrew's bundle docs][^1] designates the example Brewfile as `ruby` in the markdown.
# [^1]: https://github.com/Homebrew/brew/blob/544728fd33f0a22ed2b934bfd75b7f6612115e8d/docs/Brew-Bundle-and-Brewfile.md#L61
# vim: set filetype=ruby:
