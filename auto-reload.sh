#!/bin/bash

config_dir="$HOME/.config/waybar"
declare -a files=("${config_dir}/config.jsonc" "${config_dir}/style.css" ${config_dir}/modules/*.jsonc ${config_dir}/modules/custom/*.jsonc)
time_marker="/tmp/time-marker$(date +%s)"

# 用 trap ... EXIT。Bash 在脚本退出时（正常结束、Ctrl-C、kill 默认信号）都会执行 EXIT trap，除非被 kill -9。
cleanup() {
    rm -f "$time_marker"
}
trap cleanup EXIT

start_waybar() {
    setsid waybar 1>/dev/null 2>&1 &
}

is_waybar_exist() {
    if pidof waybar 1>/dev/null 2>&1; then
        return 0
    else
        return 1
    fi
}

check_update() {
    local f
    for f in "${files[@]}"; do
        # -nt new than
        # 仅仅只有 [ condition1 && condition2 ] 这种写法不支持
        # 下面这些判断都支持
        # [ condition1 ] && [ condition2 ]
        # [[ condition1 && condition2 ]]
        # [[ condition1 ]] && [[ condition2 ]]
        # ((condition1 && condition2))
        # ((condition1)) && ((condition2))
        [[ -e "$f" && "$f" -nt "$time_marker" ]] && return 0
    done
    return 1
}

reload_waybar() {
    pkill -SIGUSR2 waybar 1>/dev/null 2>&1
}

main() {
    echo "要监测的文件: "
    local x
    for x in "${files[@]}"; do
        echo "$x"
    done

    # 先检查 waybar 是否存在，如果不存在就创建
    ! is_waybar_exist && start_waybar

    # 创建 marker
    >"$time_marker"
    local -i interval=1

    while true; do
        if check_update; then
            if is_waybar_exist; then
                reload_waybar
            else
                start_waybar
            fi
            >"$time_marker"
        fi
        sleep "$interval"
    done

    return 0
}

main "$@"
