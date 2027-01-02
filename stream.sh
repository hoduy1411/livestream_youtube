#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
VIDEO_FILE="${SCRIPT_DIR}/media/sleep_songs_loop_10s.mp4"
AUDIO_FILE="${SCRIPT_DIR}/media/sleep_songs_36.mp3"
STREAM_KEY="${STREAM_KEY:-db58-zhwk-k590-cv2t-53kw}"

if [[ -z "${STREAM_KEY}" ]]; then
  echo "Set STREAM_KEY to your YouTube stream key before running this script." >&2
  exit 1
fi

ffmpeg -hide_banner -loglevel warning \
  -re -stream_loop -1 -i "${VIDEO_FILE}" \
  -re -stream_loop -1 -i "${AUDIO_FILE}" \
  -map 0:v:0 -map 1:a:0 \
  -c:v libx264 -preset veryfast -tune zerolatency \
  -b:v 4500k -maxrate 4500k -bufsize 9000k \
  -vf "scale=1920:1080:force_original_aspect_ratio=decrease,pad=1920:1080:(ow-iw)/2:(oh-ih)/2,fps=30,format=yuv420p" \
  -g 60 -keyint_min 60 -sc_threshold 0 \
  -c:a aac -b:a 128k -ar 48000 -ac 2 \
  -f flv "rtmp://a.rtmp.youtube.com/live2/${STREAM_KEY}"
