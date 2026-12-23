# ~/Videos/2026-11-17_233741.mp4
OUTPUT="$HOME/Videos/$(date +'%Y-%m-%d_%H%M%S')".mp4

function flush_waybar_status() {
    pkill -RTMIN+8 waybar # 立即刷新，不需要等到下一个 interval
}


function clean() {
    rm -f "$HOME/.cache/recorder-start"
}

function record() {
    # 质量还是速度？ $1
    # 全屏还是选区？ $2
    if [[ "$1" == "speed" ]]; then
        if [[ "$2" == "all" ]]; then
            # 效率 + 全屏
            wf-recorder \
                --audio="bluez_output.CC_14_BC_7B_73_8B.1.monitor" \
                -c libx264 -p preset=ultrafast -p tune=zerolatency \
                -p crf=23 \
                -x yuv420p -p colorspace=bt709 -p color_range=tv \
                -f "$OUTPUT" 1>/dev/null 2>&1 &
        else
            # 效率 + 选区
            local area=$(slurp)
            if [[ -z "$area" ]]; then
                notify-send "屏幕录制终止"
                exit 1
            fi
            wf-recorder \
                -g "$area" \
                --audio="bluez_output.CC_14_BC_7B_73_8B.1.monitor" \
                -c libx264 -p preset=ultrafast -p tune=zerolatency \
                -p crf=23 \
                -x yuv420p -p colorspace=bt709 -p color_range=tv \
                -f "$OUTPUT" 1>/dev/null 2>&1 &
        fi
    elif [[ "$1" == "quality" ]]; then
        if [[ "$2" == "all" ]]; then
            # 质量 + 全屏
            wf-recorder \
                --audio="bluez_output.CC_14_BC_7B_73_8B.1.monitor" \
                -c libx264 \
                -p crf=20  \
                -p preset=medium \
                -x yuv420p       \
                -p colorspace=bt709 \ 
                -p color_range=tv \ 
                -f "$OUTPUT" \
                1>/dev/null 2>&1 &
        else
            # 效率 + 选区
            local area=$(slurp)
            if [[ -z "$area" ]]; then
                notify-send "屏幕录制终止"
                exit 1
            fi
            # wf-recorder --audio="alsa_output.usb-ASUSTeK_COMPUTER_INC._C-Media_R__Audio-00.analog-stereo.monitor" -g "$area" -c libx264 -p crf=20 -p preset=medium -x yuv420p -p colorspace=bt709 -p color_range=tv -f "$OUTPUT" 1>/dev/null 2>&1 &
            wf-recorder --audio="bluez_output.CC_14_BC_7B_73_8B.1.monitor" \
                        -g "$area" \
                        -c libx264 \
                        -p crf=20 \
                        -p preset=medium \
                        -x yuv420p \
                        -p colorspace=bt709 \
                        -p color_range=tv \
                        -f "$OUTPUT" \
                        1>/dev/null 2>&1 &
        fi
    fi

    date +%s > "$HOME/.cache/recorder-start"
    flush_waybar_status
}

function main() {
    local pid=$(pidof -s wf-recorder)
    if [[ -n "${pid}" ]]; then
        local video=$(cat "$HOME/.cache/recorder-start")
        video=$(date --date="@$video" +"%Y-%m-%d_%H%M%S").mp4
        video="$HOME/Videos/$video"

        clean
        flush_waybar_status

        notify-send "屏幕录制结束"
        kill -2 "${pid}"
        # 直接打开以便于查看
        while kill -0 "$pid"; do
            sleep 0.2
        done

        notify-send "$video 录制完成"
        haruna "$video"
        return 0
    fi

    local select="all" # 默认全屏
    local flag="speed" # 默认 speed
    if [[ "$#" == "1" && "$1" == "-area" ]]; then
        select="area"
    fi

    date +%s > "$HOME/.cache/recorder-start"
    record "$flag" "$select"
    return 0
}

main "$@"
