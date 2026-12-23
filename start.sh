#!/usr/bin/env bash
set -Eeuo pipefail

: "${CHART_URL:?Set CHART_URL to your chart website URL}"
: "${MUSIC_URL:?Set MUSIC_URL to your music page or YouTube URL}"
: "${STREAM_KEY:?Set STREAM_KEY to your YouTube Live stream key}"

WIDTH="${WIDTH:-1280}"
HEIGHT="${HEIGHT:-720}"
FPS="${FPS:-30}"
VIDEO_BITRATE="${VIDEO_BITRATE:-2500k}"
AUDIO_BITRATE="${AUDIO_BITRATE:-128k}"

export DISPLAY=:99
mkdir -p /tmp/.X11-unix /tmp/chrome-chart /tmp/chrome-music

# Virtual display and lightweight window manager
Xvfb :99 -screen 0 "${WIDTH}x${HEIGHT}x24" -ac +extension RANDR >/tmp/xvfb.log 2>&1 &
XVFB_PID=$!
sleep 2
openbox >/tmp/openbox.log 2>&1 &
OPENBOX_PID=$!

# Start a private PulseAudio server for browser audio capture
pulseaudio --daemonize=yes --exit-idle-time=-1 --log-target=file:/tmp/pulseaudio.log
pactl load-module module-null-sink sink_name=stream_sink sink_properties=device.description=StreamSink >/dev/null
pactl set-default-sink stream_sink

CHROME_FLAGS=(
  --no-sandbox
  --disable-dev-shm-usage
  --disable-gpu
  --autoplay-policy=no-user-gesture-required
  --no-first-run
  --disable-infobars
  --disable-session-crashed-bubble
  --window-size=1280,720
)

# Chart is the visible full-screen source. Music browser is kept off-canvas;
# its audio is still mixed into the PulseAudio stream.
chromium "${CHROME_FLAGS[@]}" --user-data-dir=/tmp/chrome-chart --new-window "$CHART_URL" >/tmp/chart-browser.log 2>&1 &
CHART_PID=$!
sleep 8
wmctrl -r :ACTIVE: -e 0,0,0,"$WIDTH","$HEIGHT" || true

chromium "${CHROME_FLAGS[@]}" --user-data-dir=/tmp/chrome-music --new-window "$MUSIC_URL" >/tmp/music-browser.log 2>&1 &
MUSIC_PID=$!
sleep 8
# Move music window outside the captured desktop; audio remains active.
wmctrl -l | tail -n 1 | awk '{print $1}' | while read -r win; do
  [ -n "$win" ] && wmctrl -ir "$win" -e 0,1400,0,640,360 || true
done

RTMP_URL="${RTMP_URL:-rtmp://a.rtmp.youtube.com/live2}"
DEST="${RTMP_URL}/${STREAM_KEY}"

echo "Starting stream to YouTube at ${WIDTH}x${HEIGHT} ${FPS}fps"
# Capture desktop video and browser audio, then publish to YouTube Live.
exec ffmpeg -hide_banner -loglevel warning \
  -thread_queue_size 1024 -f x11grab -draw_mouse 0 -framerate "$FPS" -video_size "${WIDTH}x${HEIGHT}" -i :99.0 \
  -thread_queue_size 1024 -f pulse -i stream_sink.monitor \
  -c:v libx264 -preset veryfast -tune zerolatency -pix_fmt yuv420p \
  -b:v "$VIDEO_BITRATE" -maxrate "$VIDEO_BITRATE" -bufsize 5000k -g "$((FPS * 2))" \
  -c:a aac -b:a "$AUDIO_BITRATE" -ar 44100 -ac 2 \
  -f flv "$DEST"
