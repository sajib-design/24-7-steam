# Render 24/7 browser-to-YouTube stream (starter)

This Docker project launches a virtual Linux desktop, opens the chart URL in the captured desktop, opens a second browser for music off-canvas, captures desktop video + PulseAudio output with FFmpeg, and publishes to YouTube Live.

## Render setup
1. Push these files to a GitHub repository.
2. In Render choose **New → Background Worker** and connect the repository.
3. Choose **Docker** as the runtime/environment.
4. Add these Environment Variables (never put secrets in GitHub):
   - `CHART_URL` = full URL of your chart page
   - `MUSIC_URL` = full URL of the music page / YouTube playlist
   - `STREAM_KEY` = YouTube Live stream key (secret)
   - Optional: `WIDTH=1280`, `HEIGHT=720`, `FPS=30`, `VIDEO_BITRATE=2500k`, `AUDIO_BITRATE=128k`
5. Deploy the worker.

## Important limitations
- This is a starter implementation, not a verified production setup. Chromium autoplay policies, website login/CAPTCHA, page layout, and YouTube playback restrictions can prevent the pages from working as expected.
- The music window is moved outside the captured 1280x720 desktop; its audio should remain captured through PulseAudio, but this must be tested.
- Render Background Workers do not provide a normal interactive Windows desktop. This project is code-driven; it does not provide a full OBS GUI or remote mouse control.
- A Render worker restart or platform maintenance can interrupt the stream. Check logs and YouTube Live health after deployment.
- Confirm Render credit/bandwidth billing before leaving it running. Continuous RTMP output can consume substantial outbound bandwidth.
- Use music you own or have permission to livestream. Some YouTube videos may block or restrict rebroadcasting.

## Local test
Build with Docker, then run with the three required environment variables. For a real stream, set the YouTube stream key as an environment variable, not in source code.
