#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
VIDEO_FILE="${SCRIPT_DIR}/media/sleep_songs_loop_8s_18122026.mp4"
SOURCE_AUDIO_FILE="${SCRIPT_DIR}/media/sleep_songs_33_audio.MP3"
AUDIO_FILE="${SCRIPT_DIR}/media/sleep_songs_33_audio.m4a"
STREAM_KEY="${STREAM_KEY:-xh5f-qkam-rfg4-ba5h-6tc4}"

if [[ ! -f "${SOURCE_AUDIO_FILE}" ]]; then
  echo "Audio file not found: ${SOURCE_AUDIO_FILE}" >&2
  exit 1
fi

if [[ ! -f "${AUDIO_FILE}" || "${SOURCE_AUDIO_FILE}" -nt "${AUDIO_FILE}" ]]; then
  echo "Preparing audio input..."
  ffmpeg -hide_banner -loglevel warning -y \
    -i "${SOURCE_AUDIO_FILE}" \
    -map 0:a:0 -vn -c:a aac -b:a 128k -ar 48000 -ac 2 \
    -movflags +faststart "${AUDIO_FILE}"
fi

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
