function fzf_keybindings --description "Search active fish keybindings with fzf"
    # Detect the current mode (default, insert, visual, etc.)
    set -l mode $fish_bind_mode
    test -z "$mode"; and set mode default

    # Ensure SHELL is fish so fzf preview can inspect fish functions
    set -lx SHELL (command -v fish)

    # Use _fzf_wrapper if available (from fzf.fish), otherwise plain fzf
    set -l fzf_cmd (type -q _fzf_wrapper && echo _fzf_wrapper || echo fzf)

    bind -M $mode | string match "bind *" \
                  | string match -v "*'' self-insert*" \
                  | string replace -r "^bind (--preset )?(-M \S+ )?" "" \
                  | string replace -a "\\n" " " \
                  | string replace -a "\\ " " " \
                  | while read -l line
                      set -l parts (string split -m 1 " " -- $line)
                      set -l raw $parts[1]

                      # 1. Clean known terminal CSI escape sequences
                      set -l key (string replace "\\e\\[1\\;9A" "alt-up" -- $raw)
                      set key (string replace "\\e\\[1\\;9B" "alt-down" -- $key)
                      set key (string replace "\\e\\[1\\;9C" "alt-right" -- $key)
                      set key (string replace "\\e\\[1\\;9D" "alt-left" -- $key)
                      set key (string replace "\\e\\[A" "up" -- $key)
                      set key (string replace "\\e\\[B" "down" -- $key)
                      set key (string replace "\\e\\[C" "right" -- $key)
                      set key (string replace "\\e\\[D" "left" -- $key)
                      set key (string replace "\\e\\[3~" "delete" -- $key)
                      set key (string replace "\\e\\[H" "home" -- $key)
                      set key (string replace "\\e\\[F" "end" -- $key)
                      set key (string replace "\\e\\[5~" "pageup" -- $key)
                      set key (string replace "\\e\\[6~" "pagedown" -- $key)
                      set key (string replace "\\e\\[Z" "shift-tab" -- $key)

                      # 2. Clean Alt / Ctrl / Escape notation
                      set key (string replace "ctrl-\\[" "ctrl-[ (esc)" -- $key)
                      set key (string replace "\\e\\t" "alt-tab" -- $key)
                      set key (string replace "\\e\\r" "alt-enter" -- $key)

                      if string match -q "\\e\\c*" -- $key
                          set key (string replace "\\e\\c" "ctrl-alt-" -- $key)
                      else if string match -q "\\e*" -- $key
                          set key (string replace "\\e" "alt-" -- $key)
                      else if string match -q "\\c*" -- $key
                          set key (string replace "\\c" "ctrl-" -- $key)
                      end

                      # 3. Strip backslash escapes on special punctuation ($, ;, ~, \", *, etc.)
                      if test "$key" = "\\"
                          set key "\\"
                      else
                          set key (string replace -a "\\" "" -- $key)
                      end

                      set -l cmd (string trim -- (string replace -a -r "\\s+" " " -- $parts[2]))
                      printf "%-20s %s\n" $key $cmd
                  end \
                  | $fzf_cmd \
                     --header="Key                  Action / Command (Esc/Enter to dismiss)" \
                     --prompt="keybindings for $mode> " \
                     --height=75% \
                     --layout=reverse \
                     --border \
                     --ansi \
                     --preview-window="down:50%:wrap" \
                     --preview='
                         set -l parts (string split -m 1 "  " -- (string trim -- {}))
                         set -l key (string trim -- $parts[1])
                         set -l cmd (string trim -- $parts[2])
                         echo "Key:     $key"
                         echo "Command: $cmd"
                         echo ""
                         set -l cmd_tokens (string match -r -a -- "\\S+" -- $cmd)
                         set -l target_fn ""
                         if test (count $cmd_tokens) -ge 1; and functions -q $cmd_tokens[-1]
                             set target_fn $cmd_tokens[-1]
                         else if test (count $cmd_tokens) -ge 1; and functions -q $cmd_tokens[1]
                             set target_fn $cmd_tokens[1]
                         end

                         if test -n "$target_fn"
                             if type -q bat
                                 functions $target_fn | bat --style=numbers --color=always -l fish
                             else if type -q batcat
                                 functions $target_fn | batcat --style=numbers --color=always -l fish
                             else
                                 functions $target_fn
                             end
                         else
                             type $cmd_tokens[-1] 2>/dev/null; or echo "Builtin / readline command: $cmd"
                         end
                     '

    commandline -f repaint
end
