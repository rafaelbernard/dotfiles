
# Added by Kiro CLI
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="${PATH:+$PATH:}$HOME/.local/bin" ;; esac


# Keyboard {{{
# map caps to control
setxkbmap -option caps:ctrl_modifier

# }}}



