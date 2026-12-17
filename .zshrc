stty -ixon # Important, enable keys like ctrl+S

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ---------------------------------------------------------------------------
# Completion
# ---------------------------------------------------------------------------
zstyle ':completion:*' auto-description 'argument: %d'
zstyle ':completion:*' completer _expand _complete _ignored _correct _approximate
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|[._-]=** r:|=**' 'l:|=* r:|=*'
zstyle ':completion:*' prompt '%e err'

autoload -Uz compinit
compinit

# ---------------------------------------------------------------------------
# History (atuin keeps the full history, this is only the zsh fallback)
# ---------------------------------------------------------------------------
setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt EXTENDED_HISTORY

HISTFILE=~/.histfile
HISTSIZE=1000
SAVEHIST=1000

# ---------------------------------------------------------------------------
# Keybindings
# ---------------------------------------------------------------------------
bindkey -e

bindkey '\e[A' history-search-backward # Up
bindkey '\e[B' history-search-forward  # Down
bindkey '\e[5~' backward-word          # Page Up
bindkey '\e[1;5D' backward-word        # Ctrl+Left
bindkey '\e[6~' forward-word           # Page Down
bindkey '\e[1;5C' forward-word         # Ctrl+Right
bindkey '\e[H' beginning-of-line       # Home
bindkey '\e[F' end-of-line             # End
bindkey '^H' backward-delete-word      # Ctrl+Backspace

# Toggle "sudo " at the start of the line (F1 or Ctrl+S)
sudo-at-begin () {
	if [ "${BUFFER:0:5}" = "sudo " ]; then
		zle backward-char -n 5
		BUFFER=${BUFFER:5}
	else
		BUFFER="sudo "$BUFFER
		zle forward-char -n 5
	fi
}
zle -N sudo-at-begin
bindkey '\eOP' sudo-at-begin
bindkey -r '^S'
bindkey '^S' sudo-at-begin

# Previous command with sudo (Ctrl+Up)
sudo-previous () {
	zle history-search-backward
	zle sudo-at-begin
}
zle -N sudo-previous
bindkey '\e[1;5A' sudo-previous

# Don't wait for a key sequence after ESC (instant helix mode switch)
KEYTIMEOUT=1

# ---------------------------------------------------------------------------
# PATH and environment
# ---------------------------------------------------------------------------
export PATH="$HOME/.atuin/bin:$HOME/.opencode/bin:$HOME/.cargo/bin:$HOME/.local/bin:$HOME/bin:$PATH:$HOME/installation/flutter/bin"

export EDITOR=hx
[ -d ~/code/helix/runtime ] && export HELIX_RUNTIME=~/code/helix/runtime
export XKB_DEFAULT_LAYOUT=fr
export PROMPT='%(!.%F{red}.%F{green})[%F{cyan}%5~%(?.. %F{red}%?)%(!.%F{red}.%F{green})]%f%(!.%F{red}#.%F{green}>)%f'

# Wayland
export MOZ_ENABLE_WAYLAND=1
export MOZ_DBUS_REMOTE=1
export QT_QPA_PLATFORM="wayland;xcb"
export QT_QPA_PLATFORM_PLUGIN_PATH=/usr/lib/qt/plugins
export CLUTTER_BACKEND=wayland
export SDL_VIDEODRIVER=wayland
export GTK_THEME=Adwaita:dark
export QT_STYLE_OVERRIDE=Adwaita-Dark
export GDK_BACKEND=wayland

# ---------------------------------------------------------------------------
# Aliases and functions
# ---------------------------------------------------------------------------
alias sway="~/script/init-sway"
alias ap="~/script/ap.sh"
alias wtyp="typst watch --open zathura"
alias copilot="copilot --model gpt-5-mini"
alias claude-nsigma='CLAUDE_CODE_OAUTH_TOKEN=$(<~/.config/claude-nsigma-token) claude'

if command -v eza > /dev/null 2>&1; then
	alias ls="eza --icons auto"
fi
if command -v bat > /dev/null 2>&1; then
	alias cat="bat"
fi

# Set the alacritty window title while helix runs
hx () {
	[[ $TERM == "alacritty" ]] && echo -n "\e]2;Helix - ${$(pwd)##*/}\007"
	command hx "$@"
	local exit_code=$?
	[[ $TERM == "alacritty" ]] && echo -n "\e]2;Alacritty\007"
	return $exit_code
}

# ---------------------------------------------------------------------------
# Plugins and prompt
# ---------------------------------------------------------------------------
source ~/.zsh/plugins/zsh-helix-mode/zsh-helix-mode.plugin.zsh
source ~/.zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
zhm-add-update-region-highlight-hook
source ~/.zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
if [[ $TERM = (alacritty|xterm-256color) ]]; then # Load modules only in alacritty or xterm-256color, not in TTY
	source ~/.zsh/powerlevel10k/powerlevel10k.zsh-theme
	[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
fi

# ---------------------------------------------------------------------------
# Tools
# ---------------------------------------------------------------------------
if command -v zoxide > /dev/null 2>&1; then
	source ~/.config/.zoxide
	alias cd="z"
fi

if command -v atuin > /dev/null 2>&1; then
	eval "$(atuin init zsh)"
fi

# Atuin in zsh-helix-mode keymaps (needs both atuin and zsh-helix-mode loaded)
if (( $+functions[zhm_wrap_widget] && $+widgets[atuin-up-search] )); then
	zhm_wrap_widget atuin-up-search zhm_atuin_up_search
	zhm_wrap_widget atuin-search    zhm_atuin_search
	for km in hxins hxnor; do
		bindkey -M $km '^[[A' zhm_atuin_up_search
		bindkey -M $km '^[OA' zhm_atuin_up_search
		bindkey -M $km '^R'   zhm_atuin_search
	done
	unset km
fi

# ---------------------------------------------------------------------------
# Machine-specific
# ---------------------------------------------------------------------------
if [ $HOST = "julien-pc-fixe" ]; then
	export WLR_NO_HARDWARE_CURSORS=1
fi

export JAVA_HOME="/usr/lib/jvm/java-21-openjdk/"

export ANTLR4_TOOLS_ANTLR_VERSION=4.13.2
export CLASSPATH="/usr/share/java/antlr-4.13.2-complete.jar:$CLASSPATH"
export ANTLR4=antlr4

# Vivado
if [ -e /opt/Xilinx/ ]; then
	source /opt/Xilinx/2025.1/Vivado/settings64.sh
fi

# ---------------------------------------------------------------------------
# Launch sway in the tty1 (keep last so sway inherits the environment above)
# ---------------------------------------------------------------------------
if [[ $TTY = "/dev/tty1" ]]; then
	sway
fi
