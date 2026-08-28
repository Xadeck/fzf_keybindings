# fzf_keybindings is only meant for interactive use
status is-interactive || exit

# Allow user to configure custom key sequence in config.fish (default: alt-?)
set -q fzf_keybindings_sequence; or set -g fzf_keybindings_sequence "alt-?"

function _fzf_keybindings_install --on-variable fish_key_bindings
    # Bind in both default (normal) and insert modes
    for mode in default insert
        bind -M $mode $fzf_keybindings_sequence fzf_keybindings
    end
end

# Install bindings on shell startup
_fzf_keybindings_install

function _fzf_keybindings_uninstall --on-event fzf_keybindings_uninstall
    for mode in default insert
        bind -M $mode -e $fzf_keybindings_sequence
    end
    functions -e fzf_keybindings _fzf_keybindings_install _fzf_keybindings_uninstall
end
