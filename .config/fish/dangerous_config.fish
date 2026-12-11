# dangerous prompt colors, sheikah slate set. mirrors kitty.conf
# indices: 3 symbols, 4 git, 5 insert mode, 7 error, 12 last status ok
set -g dangerous_colors E9E1D1 C89D54 C89D54 FF9E2C D8B36A F15050 F15050 D8A94E B8B3A8 D8B36A 948E7E 6FD49C

# syntax highlighting, gold commands orange keywords parchment rest
set -g fish_color_normal E9E1D1
set -g fish_color_command D8A94E
set -g fish_color_param E9E1D1
set -g fish_color_keyword FF9E2C
set -g fish_color_quote 948E7E
set -g fish_color_redirection C89D54
set -g fish_color_end C89D54
set -g fish_color_error F15050
set -g fish_color_comment 948E7E
set -g fish_color_operator FF9E2C
set -g fish_color_escape FF9E2C
set -g fish_color_cwd D8B36A
set -g fish_color_cwd_root F15050
set -g fish_color_status F15050
set -g fish_color_match --background=5C4A2A
set -g fish_color_selection --background=8C6D3F
set -g fish_color_search_match --background=8C6D3F --bold
set -g fish_color_history_current --bold
# cursor color per bind mode, theme default was solarized blue etc
set -g dangerous_cursors "\e]12;#D8B36A\a" "\e]12;#C89D54\a" "\e]12;#FF9E2C\a" "\e]12;#C89D54\a"
set -g fish_pager_color_prefix E9E1D1
set -g fish_pager_color_completion B8B3A8
set -g fish_pager_color_description 948E7E
set -g fish_pager_color_progress C89D54
set -g fish_pager_color_selected_background --background=C89D54
