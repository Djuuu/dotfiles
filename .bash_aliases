
# ls aliases
alias ls='ls --color=auto'
alias  l='ls -lhA'
alias ll='ls -lh'

# Navigation
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias ......='cd ../../../../..'

mkcd() {  mkdir -p "$1" && cd "$1"; } # Create a directory and cd into it

# Default to human-readable figures
alias df='df -h'
alias du='du -h'

# Misc.
alias less='less -R -X -F --mouse' # --RAW-CONTROL-CHARS --no-init --quit-if-one-screen
alias grep='grep --color=auto'    # show differences in colour
alias egrep='egrep --color=auto'  # show differences in colour
alias fgrep='fgrep --color=auto'  # show differences in colour
alias rsynca='rsync -avzP'
alias h='history'

hgrep() { history | grep "$@"; } # Search command history

alias please='sudo $(fc -nl -1)'

if ! command -v bat > /dev/null && command -v batcat > /dev/null; then
    alias bat="batcat"
fi
if command -v bat > /dev/null 2>&1; then
    alias batc="bat --color=always"
    alias rat="bat --paging=never"
    if command -v fzf > /dev/null 2>&1; then
        alias batz="fzf --style full --preview 'bat --color=always {}' --bind 'focus:transform-header:file --brief {}' --bind 'ctrl-/:change-preview-window(down|hidden|)'"
    fi
else
    alias bat="cat"
    alias rat="cat"
fi

alias bell='printf "\a"'
if command -v powershell.exe >/dev/null; then
    alias alert='notify "$([[ $? == 0 ]] && echo ✔ || echo ✘) $(history 1 | sed -E "s/^\s*[0-9]+\s*//;s/[;&|]\s*alert$//")"'
fi

alias nowrap='cut -c 1-$COLUMNS'
# shellcheck disable=SC2154 # $w and $r are perl's, single-quoted
alias pelide='perl -CSD -lne '\''BEGIN { $w = shift; $r = int(($w - 1) / 2) } print length > $w ? substr($_, 0, $w - 1 - $r) . "\x{2026}" . substr($_, length() - $r) : $_'\'' "${COLUMNS:-80}"'
# shellcheck disable=SC2154 # $w and $r are perl's, single-quoted
alias pelidec='perl -CSD -lne '\''
    BEGIN { $w = shift; $r = int(($w - 1) / 2); $l = $w - 1 - $r } ($v = $_) =~ s/\e\[[0-9;]*m//g;
    if (length($v) > $w) { $n = 0; $o = ""; $e = length($v) - $r;
      for (split /(\e\[[0-9;]*m)/) { if (/^\e/) { $o .= $_; next }
        for $c (split //) { $o .= "\x{2026}" if $n == $l; $o .= $c if $n < $l || $n >= $e; $n++ } }
        $_ = $o; } print'\'' "${COLUMNS:-80}"'
# shellcheck disable=SC2142 # $0 is awk's, single-quoted
alias aelide='awk -v w="${COLUMNS:-80}" '\''{ r = int((w - 1) / 2); print (length($0) > w ? substr($0, 1, w - 1 - r) "…" substr($0, length($0) - r + 1) : $0) }'\'''
if command -v perl > /dev/null 2>&1
    then alias elide='pelide'
    else alias elide='aelide'; fi

alias sshagentstart='eval `ssh-agent -s` && ssh-add'
alias sshs="sshs --color emerald --sort-fancy --exit"

alias ff='fastfetch'

alias wget='wget --hsts-file=${XDG_DATA_HOME:-$HOME/.local/share}/wget-hsts'

# Git
alias g='git-graph-status-page --pretty=graph-dyn-t'
alias gg='git context-graph --pretty=graph-dyn-t --first-parent | git-graph-prettify'
alias gga='git context-graph --pretty=graph-dyn-t --first-parent --all | git-graph-prettify'
alias ggv='git context-graph --pretty=graph-dyn-t --no-first-parent | git-graph-prettify'
alias ggva='git context-graph --pretty=graph-dyn-t --no-first-parent --all | git-graph-prettify'
alias ggav='ggva'
alias ggp='git-context-graph-page'

alias lg='lazygit'
alias zg='lazygit'

# Git - mu-repo
alias gm='git mu'
alias gmst='git mu status --short --branch'
alias gmr='git mu register'
alias gml='git mu list'
alias gmg='git mu group'
alias gmgs='git mu group switch'

# Tmux
alias t=tmac
command -v complete >/dev/null 2>&1 &&
    complete -F _tmac_complete t
alias tg="tmux-grid"
alias tg2="tmux-grid -n 2"
alias tg4="tmux-grid -n 4"
alias tg6="tmux-grid -n 6"

# Turn off stuck mouse, extended keys and alternate screen modes (press Enter first; see also `reset`)
alias term-fix="printf '\e[?1000l\e[?1002l\e[?1003l\e[?1006l\e[>4;0m\e[?1049l'"
# Show current tmux pane modes (clean: key=VT10x mouse=0 alt=0)
alias term-check='tmux display -p -t "$TMUX_PANE" "key=#{pane_key_mode} mouse=#{mouse_any_flag} alt=#{alternate_on}"'
## Simulate a crashed full-screen app: leave alternate screen, mouse and extended keys on (for testing)
#alias term-break="printf '\e[?1049h\e[?1002h\e[?1006h\e[>4;2m'"

# Docker
alias dc='docker compose'
alias lzd='lazydocker'
alias zd='lazydocker'
alias ctop='docker run --rm -it --name=ctop-$(docker ps -f name=ctop | wc -l) -v /var/run/docker.sock:/var/run/docker.sock:ro quay.io/vektorlab/ctop:latest'
alias dockly='docker run --rm -it -v /var/run/docker.sock:/var/run/docker.sock:ro lirantal/dockly'
