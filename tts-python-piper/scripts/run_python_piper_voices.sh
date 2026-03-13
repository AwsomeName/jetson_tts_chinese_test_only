#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/nvidia/test-xinfer/test-melo/tts-python-piper"
CONTAINER="${CONTAINER:-sm_robot_gpu_debug}"
PROXY_HOST_PORT="${PROXY_HOST_PORT:-192.168.8.25:10794}"

docker exec "${CONTAINER}" bash -lc "
set -e
export http_proxy=http://${PROXY_HOST_PORT}
export https_proxy=http://${PROXY_HOST_PORT}
/work/tts-python-piper/.mamba/envs/piper310/bin/python /work/tts-python-piper/scripts/run_python_piper_voices.py > /work/tts-python-piper/logs/run_python_piper_voices.log 2>&1
chown -R 1000:1000 /work/tts-python-piper
"

cat "${ROOT}/out/python_piper_voices_bench.json"
