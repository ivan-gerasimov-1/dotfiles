# zsh
## Completion

# Without the cache dir compinit can't write the dump and rescans fpath on every start (~200 ms)
[[ -d $XDG_CACHE_HOME/zsh ]] || mkdir -p "$XDG_CACHE_HOME/zsh"
autoload -Uz compinit
compinit -C -d "$XDG_CACHE_HOME/zsh/.zcompdump"

## History
HISTFILE="$XDG_STATE_HOME/zsh/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000

setopt SHARE_HISTORY
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

# 3rd party tools config

# fnm owns Node.js; mise owns the other CLI tools.
# fnm: not cached, the output holds a per-session path (FNM_MULTISHELL_PATH)
eval "$(fnm env --use-on-cd --version-file-strategy=recursive --log-level=error)"

# mise: activate before initializing the tools it manages.
if (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
fi

# _cached_init <cmd> [args...]: put in REPLY the path to a file with the output of `<cmd> args`.
# The file is rebuilt when the binary (path or mtime, e.g. after brew upgrade) or the args change.
# Saves a process per tool on every start. Source the file at top level, not inside a function,
# so that typeset in the script stays global.
zmodload -F zsh/stat b:zstat
_cached_init() {
  local bin=${commands[$1]} cache="$XDG_CACHE_HOME/zsh/init-$1.zsh" key line
  local -a mtime
  [[ -n $bin ]] || return 1
  zstat -A mtime +mtime -- "${bin:A}" || return 1
  key="# ${bin:A} $mtime[1] $*"
  if [[ ! -r $cache ]] || ! read -r line < "$cache" || [[ $line != "$key" ]]; then
    if ! { print -r -- "$key" && "$@" } >| "$cache.$$" 2>/dev/null; then
      rm -f "$cache.$$"
      return 1
    fi
    mv -f "$cache.$$" "$cache"
  fi
  REPLY=$cache
}

# fzf
_cached_init fzf --zsh && source "$REPLY"

# zoxide
_cached_init zoxide init zsh && source "$REPLY"

# Starship
_cached_init starship init zsh && source "$REPLY"

# Worktrunk
_cached_init wt config shell init zsh && source "$REPLY"

# User config
source "$XDG_CONFIG_HOME/zsh/package-manager.zsh"

# Plugins
for f in "$XDG_CONFIG_HOME"/zsh/plugins/*/*.zsh(DN); do source "$f"; done

## Aliases

### Brew
alias brew:update="brew update && brew outdated"
alias brew:up="brew:update && brew upgrade -y && brew:cleanup"
alias brew:cleanup="brew autoremove && brew cleanup --prune=all"
alias brew:why="brew uses --installed --recursive"

### Claude Code
alias cc="claude"
alias сс="claude"

### Lazygit
alias lg="lazygit"

### Lazydocker
alias ld="lazydocker"

### nvim
alias vi="nvim"
alias vim="nvim"

### eza
alias ls="eza -a --color=never --oneline --show-symlinks"
alias tree="eza -a --tree --group-directories-first --level 2 --color=never --show-symlinks"

