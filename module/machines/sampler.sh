#!/bin/sh
interval=$1
shift
delay=0.5

list_disks() {
    if [ "$1" = auto ]; then
        df -Pkl -x tmpfs -x devtmpfs -x efivarfs -x overlay -x squashfs -x vfat
    else
        df -Pk -- "$@"
    fi 2>/dev/null | awk 'NR > 1 && !seen[$1]++ {
        mount = $6
        for (i = 7; i <= NF; i++) mount = mount " " $i
        print "disk", $2, $3, $4, mount
    }'
}

while :; do
    awk '
        /^(MemTotal|MemAvailable|SwapTotal|SwapFree):/ { value[$1] = $2 }
        /^cpu / { for (i = 2; i <= 8; i++) total += $i; idle = $5 }
        END {
            print "ram", value["MemTotal:"], value["MemAvailable:"]
            print "swap", value["SwapTotal:"], value["SwapFree:"]
            printf "cpu %.0f %.0f\n", total, idle
        }' /proc/meminfo /proc/stat
    for battery in /sys/class/power_supply/BAT*; do
        [ -r "$battery/capacity" ] || continue
        echo "battery $(cat "$battery/capacity") $(cat "$battery/status")"
        break
    done
    [ $# -eq 0 ] || list_disks "$@"
    echo end || exit
    sleep "$delay"
    delay=$interval
done
