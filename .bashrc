#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='eza -lh --icons --git'
alias lsa='eza -lah --icons --git'
alias grep='grep --color=auto'
__update_prompt() {
    local exit_code=$?
    if (( exit_code == 0 )); then
        __prompt_ok='>'
        __prompt_err=''
    else
        __prompt_ok=''
        __prompt_err='✗'
    fi
    return "$exit_code"
}
if [[ "${PROMPT_COMMAND[*]:-}" != *'__update_prompt'* ]]; then
    if [[ "$(declare -p PROMPT_COMMAND 2>&1)" == "declare -a"* ]]; then
        PROMPT_COMMAND=('__update_prompt' "${PROMPT_COMMAND[@]}")
    else
        PROMPT_COMMAND="__update_prompt${PROMPT_COMMAND:+;${PROMPT_COMMAND}}"
    fi
fi
PS1='\W \[\e[31m\]${__prompt_err}\[\e[0m\]${__prompt_ok} '

# pacman stuff
alias add-yay='yay -S'
alias remove='sudo pacman -Rns'
alias add="sudo pacman -S"

# zoxide stuff (cd alternate)
_ZO_ECHO=0
eval "$(zoxide init --cmd cd bash)"
