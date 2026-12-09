#!/usr/bin/env bash

# kubectl
if command -v kubectl &>/dev/null; then
  source <(kubectl completion bash)
  complete -o default -F __start_kubectl k
fi

# tab completion for many Bash commands
# $HOMEBREW_PREFIX is resolved in env.bash; bash_completion.sh also loads the
# Homebrew v1 completions in $BASH_COMPLETION_COMPAT_DIR by itself
if [ -r "$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh" ]; then
  export BASH_COMPLETION_COMPAT_DIR="$HOMEBREW_PREFIX/etc/bash_completion.d"
  # shellcheck disable=SC1091
  source "$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh"
elif [ -f /usr/share/bash-completion/bash_completion ]; then # ubuntu / arch
  # shellcheck disable=SC1091
  source /usr/share/bash-completion/bash_completion
elif [ -f /etc/bash_completion ]; then
  # shellcheck disable=SC1091
  source /etc/bash_completion
fi

# export
complete -o nospace -S = -W "$(printenv | awk -F= "{print \$1}")" export

# Add tab completion for SSH hostnames based on ~/.ssh/config, ignoring wildcards
# https://dev.to/ahmedmusallam/how-to-autocomplete-ssh-hosts-1hob
[ -e "$HOME/.ssh/config" ] && complete -o "default" -o "nospace" -W "$(grep -E "^Host[[:space:]]" "$HOME/.ssh/config" | grep -v "[?*]" | cut -d " " -f2- | tr ' ' '\n')" scp sftp ssh
