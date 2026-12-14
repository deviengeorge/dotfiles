#!/bin/bash
# Toggle camera - real camera stays OFF by default, only activates on toggle

STATE_FILE="/tmp/.camera_state"
REAL_CAM="/dev/video0"
VIRTUAL_CAM="/dev/video10"
PID_FILE="/tmp/.camera_feed.pid"

if [ -f "$STATE_FILE" ]; then
    # Camera is on, turn it off - kill real feed, show placeholder
    if [ -f "$PID_FILE" ]; then
        kill "$(cat "$PID_FILE")" 2>/dev/null
        wait "$(cat "$PID_FILE")" 2>/dev/null
        rm "$PID_FILE"
    fi
    # Show "Be right back" placeholder
    ffmpeg -f lavfi -i "color=c=#1a1a2e:s=640x480:r=5" \
        -vf "drawtext=text='Be Right Back':fontcolor=white:fontsize=42:x=(w-text_w)/2:y=(h-text_h)/2-30:font=Sans:borderw=2:bordercolor=black, \
             drawtext=text='Just a moment...':fontcolor=#aaaaaa:fontsize=22:x=(w-text_w)/2:y=(h-text_h)/2+30:font=Sans" \
        -f v4l2 -pix_fmt yuv420p "$VIRTUAL_CAM" &>/dev/null &
    echo $! > "${PID_FILE}.placeholder"
    rm "$STATE_FILE"
else
    # Camera is off, turn it on - kill placeholder, start real feed
    if [ -f "${PID_FILE}.placeholder" ]; then
        kill "$(cat "${PID_FILE}.placeholder")" 2>/dev/null
        rm "${PID_FILE}.placeholder"
    fi
    ffmpeg -f v4l2 -i "$REAL_CAM" -f v4l2 -pix_fmt yuv420p "$VIRTUAL_CAM" &>/dev/null &
    echo $! > "$PID_FILE"
    touch "$STATE_FILE"
fi
