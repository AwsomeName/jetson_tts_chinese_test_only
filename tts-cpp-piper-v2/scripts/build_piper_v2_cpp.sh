#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/nvidia/test-xinfer/test-melo/tts-cpp-piper-v2"
CONTAINER="${CONTAINER:-sm_robot_gpu_debug}"
PROXY_HOST_PORT="${PROXY_HOST_PORT:-192.168.8.25:10794}"

mkdir -p "${ROOT}"

docker exec "${CONTAINER}" bash -lc "
set -e
export http_proxy=http://${PROXY_HOST_PORT}
export https_proxy=http://${PROXY_HOST_PORT}
export all_proxy=socks5://${PROXY_HOST_PORT}

apt-get update -y
apt-get install -y --no-install-recommends build-essential cmake pkg-config libespeak-ng-dev git ca-certificates

if [ ! -d /work/tts-cpp-piper-v2/piper-src/.git ]; then
  rm -rf /work/tts-cpp-piper-v2/piper-src
  git clone --depth 1 https://github.com/rhasspy/piper /work/tts-cpp-piper-v2/piper-src
fi

cd /work/tts-cpp-piper-v2/piper-src
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j4
ls -lh /work/tts-cpp-piper-v2/piper-src/build/piper
"
