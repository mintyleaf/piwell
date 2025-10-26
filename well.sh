#!/bin/bash

# Dry/wet volume for mic reverb and dry channels
MIC_DRY=0.125
MIC_WET=3.0
# List of delays in ms for echo effect
ECHO_DELAYS="100|300|700|1200"
# List of delay decays ("loudness of reflected signal"; needs to be the same count as delays above)
ECHO_GAINS="0.7|0.8|0.9|0.6"
# File paths
AMBIENT_FILE="ambient.wav"
BIRDS_FILE="birdcall.wav"
IR_FILE="impulse_response.wav"
# Alsa input/output devices, see alsamixer or so
MIC_INPUT_DEVICE="default:1"
OUTPUT_DEVICE="default:1"

if [ ! -f "$AMBIENT_FILE" ] || [ ! -f "$BIRDS_FILE" ] || [ ! -f "$IR_FILE" ]; then
    echo "Error: One or more required audio files not found."
    echo "Please ensure ambient.wav, birds.wav, and impulse_response.wav are in this directory."
    exit 1
fi

ffmpeg \
  -stream_loop -1 -i "$AMBIENT_FILE" \
  -stream_loop -1 -i "$BIRDS_FILE" \
  -f alsa -i "$MIC_INPUT_DEVICE" \
  -i "$IR_FILE" \
  -filter_complex "\
    [0:a][1:a]amix=inputs=2[bg_audio]; \
    [2:a]asplit=3[mic_for_ducking][mic_for_reverb][mic_dry]; \
    [bg_audio][mic_for_ducking]sidechaincompress=ratio=10:threshold=0.01:attack=10:release=1000[ducked_bg]; \
    [mic_for_reverb]aecho=0.8:0.9:$ECHO_DELAYS:$ECHO_GAINS[mic_for_reverb]; \
    [mic_for_reverb][3:a]afir[mic_reverb]; \
    [mic_dry]volume=$MIC_DRY[mic_dry]; \
    [mic_reverb]volume=$MIC_REVERB[mic_reverb]; \
    [ducked_bg][mic_dry][mic_reverb]amix=inputs=3:duration=longest[final_output]"\
  -map "[final_output]" \
  -f alsa "$OUTPUT_DEVICE"
