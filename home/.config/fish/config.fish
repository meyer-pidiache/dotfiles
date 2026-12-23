if status is-interactive
    set -gx SUDO_EDITOR emacs

    fish_config prompt choose nim

    if command -q zoxide
        zoxide init fish | source
    end
end
