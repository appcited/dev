_allow_tracked_envrc() {
    local previous_status=$? status rc
    status=$(direnv status) || return "$previous_status"
    [[ $status == *$'\nFound RC allowed false\n'* ]] || return "$previous_status"
    rc=$(sed -n 's/^Found RC path //p' <<< "$status")
    [[ $rc == */.envrc ]] || return "$previous_status"
    git -C "${rc%/*}" ls-files --error-unmatch -- .envrc >/dev/null 2>&1 || return "$previous_status"
    direnv allow "$rc" || return "$previous_status"
    return "$previous_status"
}

export DIRENV_LOG_FORMAT=""
eval "$(direnv hook bash)"
PROMPT_COMMAND=(_allow_tracked_envrc "${PROMPT_COMMAND[@]}")
