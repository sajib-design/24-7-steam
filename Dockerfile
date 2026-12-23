FROM debian:bookworm-slim

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    chromium ffmpeg xvfb openbox wmctrl pulseaudio dbus-x11 ca-certificates fonts-liberation \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash streamer
WORKDIR /app
COPY start.sh /app/start.sh
RUN chmod +x /app/start.sh && chown -R streamer:streamer /app /home/streamer
USER streamer
ENV HOME=/home/streamer

ENV DISPLAY=:99 \
    WIDTH=1280 \
    HEIGHT=720 \
    FPS=30 \
    VIDEO_BITRATE=2500k \
    AUDIO_BITRATE=128k

CMD ["/app/start.sh"]
