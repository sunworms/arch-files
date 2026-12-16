if status is-interactive
    abbr lg lazygit
    abbr sd "sudo decman"
    abbr sdf "sudo decman --only files"
    abbr sdp "sudo decman --only pacman"
    abbr sda "sudo decman --only aur"
    abbr sdfp "sudo decman --only files pacman"
    abbr vcdc "vi config/dot-config"
    abbr vcds "vi config/dot-share"
    abbr vsys "vi config/system"

    set -g fish_greeting
    set -g fish_key_bindings fish_vi_key_bindings
end
if status is-login
    set -gx DIRENV_LOG_FORMAT
    set -gx EDITOR nvim
    set -gx VISUAL nvim
    set -gx SUDO_EDITOR nvim
    set -gx MANPAGER "nvim +Man!"
end

