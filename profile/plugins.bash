#!/usr/bin/env bash
# shellcheck disable=SC1091

# fzf: key bindings + completion. `fzf --bash` needs fzf >= 0.48; older distro
# packages (e.g. Ubuntu 24.04) ship the scripts under /usr/share instead.
if command -v fzf &>/dev/null; then
  if fzf_bash="$(fzf --bash 2>/dev/null)"; then
    eval "$fzf_bash"
  elif [ -f "$HOME/.fzf.bash" ]; then
    source "$HOME/.fzf.bash"
  else
    for f in /usr/share/doc/fzf/examples/{key-bindings,completion}.bash; do
      [ -f "$f" ] && source "$f"
    done
  fi
  unset fzf_bash f
fi

# nvm (lazy): sourcing nvm.sh costs ~0.25s per shell, so put the default node on
# PATH now and only load nvm itself on the first `nvm` call. A versioned default
# alias (e.g. `24`) picks the newest matching install; anything else (`node`,
# `lts/*`) falls back to the newest installed version.
export NVM_DIR="$HOME/.nvm"
if [ -s "$NVM_DIR/nvm.sh" ]; then
  _nvm_default="$(cat "$NVM_DIR/alias/default" 2>/dev/null)"
  _nvm_bin="$(find "$NVM_DIR/versions/node" -mindepth 1 -maxdepth 1 -name "v${_nvm_default#v}*" 2>/dev/null | sort -V | tail -1)"
  [ -z "$_nvm_bin" ] && _nvm_bin="$(find "$NVM_DIR/versions/node" -mindepth 1 -maxdepth 1 -name 'v*' 2>/dev/null | sort -V | tail -1)"
  [ -n "$_nvm_bin" ] && PATH="$_nvm_bin/bin:$PATH"
  unset _nvm_default _nvm_bin

  nvm() {
    unset -f nvm
    source "$NVM_DIR/nvm.sh"
    [ -s "$NVM_DIR/bash_completion" ] && source "$NVM_DIR/bash_completion"
    nvm "$@"
  }
fi

# kitty
alias icat="kitty +kitten icat"

# sdkman: must stay at the end of the file for SDKMAN to work
if [ -d "${HOME}/.sdkman" ]; then
  export SDKMAN_DIR="$HOME/.sdkman"
  [[ -s "${SDKMAN_DIR}/bin/sdkman-init.sh" ]] && source "${SDKMAN_DIR}/bin/sdkman-init.sh"
fi
