typeset -U path PATH
typeset -U fpath FPATH

if [[ -d /mnt/chromeos || -r /dev/.cros_milestone ]]; then
  unset WAYLAND_DISPLAY
fi

path=(
  "${HOME}/.local/bin"
  "${HOME}/go/bin/"
  "${KREW_ROOT:-$HOME/.krew}/bin"
  $path

)

# fpath=(
#   "${XDG_CONFIG_HOME:-${HOME}/.config}/zsh/completions"
#   $fpath
# )

if [[ -z "${HOMEBREW_PREFIX:-}" ]]; then
  for brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
    [[ -x "${brew}" ]] || continue
    eval "$("${brew}" shellenv)"
    break
  done
  unset brew
fi

if [[ -n "${HOMEBREW_PREFIX:-}" && -d "${HOMEBREW_PREFIX}/share/google-cloud-sdk" ]]; then
  export CLOUDSDK_HOME="${HOMEBREW_PREFIX}/share/google-cloud-sdk"
fi

export ANSIBLE_PYTHON_INTERPRETER=auto_silent
export CKV_SKIP_PACKAGE_UPDATE_CHECK=true

if ((${+commands[mise]})); then
  eval "$(mise activate zsh)"
fi

if ((${+commands[nvim]})); then
  export EDITOR='nvim'
  export NVIM_LOG_FILE=/dev/null
  alias vim='nvim'
else
  export EDITOR=vi
fi

export VISUAL="${EDITOR}"
export SHOW_AWS_PROMPT=false
export ZSH="${HOME}/.oh-my-zsh"

ZSH_THEME="robbyrussell"

zstyle :omz:plugins:ssh-agent quiet yes
zstyle :omz:plugins:ssh-agent lazy yes
zstyle :omz:plugins:ssh-agent lifetime 4h
zstyle ':completion:*:*:-command-:*:*' ignored-patterns 'kubectl-*' 'kubectx_*' 'OMNI_*'

plugins=(
  ${commands[(e)aws]:+aws}
  ${commands[(e)docker-compose]:+docker-compose}
  ${commands[(e)fzf]:+fzf}
  ${commands[(e)gcloud]:+gcloud}
  ${commands[(e)go]:+golang}
  ${commands[(e)ssh-agent]:+ssh-agent}
  ${commands[(e)terraform]:+terraform}
  ${commands[(e)tofu]:+opentofu}
  ${commands[(e)virtualenvwrapper.sh]:+virtualenvwrapper}
  ${commands[(e)zoxide]:+zoxide}
)

if [[ -r "${ZSH}/oh-my-zsh.sh" ]]; then
  source "${ZSH}/oh-my-zsh.sh"
fi

if ((${+commands[terragrunt]} && ${+functions[complete]})); then
  complete -o nospace -C "${commands[terragrunt]}" terragrunt
fi

if ((${+commands[kustomize]} && ${+functions[compdef]})); then
  source <("${commands[kustomize]}" completion zsh)
fi

if ((${+commands[omnictl]} && ${+functions[compdef]})); then
  source <("${commands[omnictl]}" completion zsh)
fi

aws-clear() {
  asr &>/dev/null
  asp &>/dev/null
}

aws-profile() {
  local profile

  profile=$(aws_profiles | fzf) || return
  [[ -n "${profile}" ]] || return 1

  asp "${profile}"
}

aws-region() {
  local region
  local regions_file="${HOME}/.aws/regions"

  if [[ ! -e "${regions_file}" ]]; then
    mkdir -p "${HOME}/.aws" || return
    touch "${regions_file}" || return
  fi

  if [[ ! -s "${regions_file}" ]]; then
    print -u2 "aws-region: add one region per line to ${regions_file}"
    return 1
  fi

  region=$(fzf <"${regions_file}") || return
  [[ -n "${region}" ]] || return 1

  asr "${region}"
}

lazygit() {
  command lazygit --use-config-file="${HOME}/.config/lazygit/config.yml" "$@"
}

((${+commands[bat]})) && alias cat='bat -p'
((${+commands[codex]})) && alias codex='codex --no-alt-screen'
((${+commands[lsd]})) && alias ls='lsd'
((${+commands[setxkbmap]})) && alias fix_kbd='setxkbmap us -variant intl'
((${+commands[zoxide]})) && alias cd='z'
