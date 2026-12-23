# ~/Videos/2026-11-17_233741.mp4
AUDIO="bluez_output.CC_14_BC_7B_73_8B.1.monitor"
RECORDER_START="$HOME/.cache/recorder-start"
PLAYER="haruna"

function flush_waybar_status() {
    pkill -RTMIN+8 waybar || true # 立即刷新，不需要等到下一个 interval
}


function clean() {
    rm -f "$RECORDER_START"
}

function stop_recording() {
    local pid=$(pidof -s wf-recorder)
    [[ -z "$pid" ]] && { notify-send "未在录制"; return 1; }
    kill -2 "$pid" && notify-send "屏幕录制结束"

    [[ ! -e "$RECORDER_START" ]] && { notify-send "$RECORDER_START不存在"; return 1; }
    local timestamp
    timestamp=$(<"$RECORDER_START") || { notify-send "读取$RECORDER_START失败"; return 1; }

    local output="$HOME/Videos/$(date --date @$timestamp +%Y-%m-%d_%H%M%S)".mp4
    clean
    flush_waybar_status
    
    while kill -0 "$pid" 2>/dev/null; do
        sleep 0.1
    done
    notify-send "屏幕录制完成: $output"
    "$PLAYER" "$output"
}

function start_recording() {
    local mode="$1" scope="$2"
    local timestamp=$(date +%s)
    local output="$HOME/Videos/$(date --date @$timestamp +%Y-%m-%d_%H%M%S)".mp4
    local -a args=(--audio="$AUDIO" -c libx264 -x yuv420p -p colorspace=bt709 -p color_range=tv -f "$output")
    case "$mode" in
        speed)   args+=(-p preset=ultrafast -p tune=zerolatency -p crf=23) ;;
        quality) args+=(-p preset=medium -p crf=20) ;;
        *) echo "unknown mode: $mode" >&2; return 1 ;;
    esac
    if [[ "$scope" == "area" ]]; then
        local area=$(slurp)
        [[ -z "$area" ]] && { notify-send "屏幕录制终止"; return 1; }
        args+=(-g "$area")
    fi

    printf "%s" "$timestamp" >"$RECORDER_START" 
    flush_waybar_status
    wf-recorder "${args[@]}" >/dev/null 2>&1 &
}


function main() {
    local scope="all"
    local area
    [[ "$#" -eq 1 && "$1" == "-area" ]] && scope="area"
    local rec_mode="${REC_MODE:-speed}"

    if pidof -s wf-recorder >/dev/null; then
        stop_recording
    else
        start_recording "$rec_mode" "$scope"
    fi
}

main "$@"
