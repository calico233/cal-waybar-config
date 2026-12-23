#!/usr/bin/env bash
STATE_FILE="$HOME/.cache/recorder-start"

# 在录制并且存在 STATE_FILE
if pgrep -x wf-recorder >/dev/null 2>&1 && [[ -f "$STATE_FILE" ]]; then
    start=$(cat "$STATE_FILE")
    now=$(date +%s)
    elapsed=$((now - start))
    h=$((elapsed / 3600))
    m=$(((elapsed % 3600) / 60))
    s=$((elapsed % 60))
    if [[ "$h" == "0" ]]; then
        printf '{"text":"🔴|%02d:%02d","class":"recording","tooltip":"录制中，点击停止"}' "$m" "$s"
    else
        printf '{"text":"🔴|%02d:%02d:%02d","class":"recording","tooltip":"录制中，点击停止"}' "$h" "$m" "$s"
    fi
else
    printf '{"text":"","class":"idle","tooltip":"左键：全屏录制\\n右键：选区录制\\n中键：obs"}'
fi
