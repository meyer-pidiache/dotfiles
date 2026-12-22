if status is-interactive
    fish_config prompt choose nim

    if command -q zoxide
        zoxide init fish | source
    end
end
