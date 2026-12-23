if status is-interactive; and set -q KITTY_WINDOW_ID; and not test -e $__fish_config_dir/functions/fish_greeting.fish
    function fish_greeting
        set -l state ~/.local/state
        set -q XDG_STATE_HOME; and set state $XDG_STATE_HOME
        set -l postcard $state/ii-themes/terminal/current/greeting
        if test "$II_THEMES_GREETED" = $KITTY_WINDOW_ID; or not test -f $postcard; or test $LINES -lt 22; or test $COLUMNS -lt 80
            return
        end
        set -gx II_THEMES_GREETED $KITTY_WINDOW_ID
        command cat $postcard

        read -l seconds idle </proc/uptime
        set -l minutes (math -s0 $seconds / 60)
        set -l uptime (math -s0 $minutes / 60)h(string pad -w 2 -c 0 (math $minutes % 60))
        set -l memory (string match -rg '^(?:MemTotal|MemAvailable):\s+(\d+)' </proc/meminfo)
        set -l used (math -s1 "($memory[1] - $memory[2]) / 1048576")
        set -l total (math -s0 $memory[1] / 1048576)
        set_color brblack
        echo "  $USER@$hostname  ·  $uptime  ·  $used/$total GB"
        set_color normal
    end
end
