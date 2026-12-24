#!/usr/bin/env bash

# Tmux window title for SSH panes (user@host)
# Inspired by: https://github.com/erikw/tmux-powerline/discussions/448

window_name="${1}"
pane_current_command="${2}"
pane_pid="${3}"

IS_BUSYBOX_PS=
detect_busybox_ps() {
    local ps_path

    ps_path=$(command -v ps) || return 1

    [[ -L "$ps_path" ]] &&
        [[ $(readlink "$ps_path") == *busybox ]] &&
        IS_BUSYBOX_PS="true"
}

get_child_pid() {
    local parent_pid=$1

    if [[ -n $IS_BUSYBOX_PS ]]; then
        # BusyBox: parse output manually (columns: PID PPID ...)
        ps -o pid,ppid | awk -v ppid="$parent_pid" '$2 == ppid { print $1; exit }'
    else
        # GNU ps: use --ppid option
        ps --no-headers --ppid="$parent_pid" -o pid | xargs
    fi
}

get_process_args() {
    local pid=$1

    if [[ -n $IS_BUSYBOX_PS ]]; then
        # BusyBox: extract pid from list and get args
        ps -o pid,args | awk -v pid="$pid" '$1 == pid { for(i=2; i<=NF; i++) printf "%s ", $i; exit }' | sed 's/ $//'
    else
        # GNU ps: query proper pid directly (-q) and output args
        ps --no-headers -q "$pid" -o args
    fi
}

get_ssh_args() {
    local sshpid=$1
    local sshdest
    local -a args

    # Get full command line
    read -ra args <<< "$(get_process_args "$sshpid")"

    # Let ssh parse its own options, and extract user@host
    sshdest=$(ssh -G "${args[@]:1}" 2>/dev/null |
        awk '$1 == "user" { u = $2 } $1 == "host" { h = $2 } END { if (h) print u "@" h }')

    if [[ -z $sshdest ]]; then
        return 1 # Fail (can happen when the ssh connection is closed but $window_name hasn't updated yet)
    fi

    echo -n "$sshdest"

    if [[ $window_name == '[tmux]' ]]; then
        echo -n " ${p:-}"
    fi
}

main() {
    local _w_path="#{?#{==:#{pane_current_path},${HOME}},~,#{b:pane_current_path}}"

    local p=""
    if [[ $window_name == '[tmux]' ]]; then
        p="#[fg=yellow,bold]↑#[fg=default,none]"
    fi

    local _w_title=" ${p} #W"

    case "${pane_current_command}" in
        bash|fish|ksh|zsh|sh)  _w_title=" ${p}"  ;;
        ssh)
            detect_busybox_ps
            local sshpid; sshpid=$(get_child_pid "$pane_pid")
            get_ssh_args "$sshpid" && return || _w_title=" ${p}"
            ;;

        sshs)
            detect_busybox_ps
            local sshspid; sshspid=$(get_child_pid "$pane_pid")
            local sshpid; sshpid=$(get_child_pid "$sshspid")
            if [[ -n $sshpid ]]; then
                get_ssh_args "$sshpid" && return || _w_title=" ${p}"
            fi
            ;;

        python)
            detect_busybox_ps
            local pythonpid; pythonpid=$(get_child_pid "$pane_pid")
            local cmdline; cmdline=$(get_process_args "$pythonpid")
            if [[ $cmdline =~ 'ansible/bin/python' ]]; then
                _w_title=" ${p} ansible"
            fi
            ;;
    esac

    echo -n "${_w_path}${_w_title}"
}

# echo -n "|w:${window_name}|c:${pane_current_command}|p:${pane_pid}| "
main
