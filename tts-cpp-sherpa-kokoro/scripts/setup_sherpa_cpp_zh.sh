#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/nvidia/test-xinfer/test-melo/tts-cpp-sherpa-kokoro"
MODELS_DIR="${ROOT}/models"
CONTAINER="sm_robot_debug"
IMAGE="sm_robot:v1.1"
PROXY_HOST_PORT="${PROXY_HOST_PORT:-192.168.8.25:10794}"

mkdir -p "${MODELS_DIR}" "${ROOT}/out" "${ROOT}/logs"

if ! docker ps --format '{{.Names}}' | grep -qx "${CONTAINER}"; then
  docker rm -f "${CONTAINER}" >/dev/null 2>&1 || true
  docker run -d --name "${CONTAINER}" --entrypoint bash \
    -v /home/nvidia/test-xinfer/test-melo:/work \
    -v /home/nvidia/ltsz_robot_tts:/ltsz \
    "${IMAGE}" -lc 'sleep infinity' >/dev/null
fi

docker exec "${CONTAINER}" bash -lc "command -v sherpa-onnx-offline-tts >/dev/null"

if [ ! -d "${MODELS_DIR}/vits-melo-tts-zh_en" ]; then
  if [ -d "/home/nvidia/test-xinfer/test-melo/tts-debug/models/vits-melo-tts-zh_en" ]; then
    cp -a /home/nvidia/test-xinfer/test-melo/tts-debug/models/vits-melo-tts-zh_en "${MODELS_DIR}/"
  else
    export http_proxy="http://${PROXY_HOST_PORT}"
    export https_proxy="http://${PROXY_HOST_PORT}"
    export all_proxy="socks5://${PROXY_HOST_PORT}"
    cd "${MODELS_DIR}"
    wget -c --timeout=30 --tries=5 https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/vits-melo-tts-zh_en.tar.bz2
    tar xf vits-melo-tts-zh_en.tar.bz2
  fi
fi

ls -lh "${MODELS_DIR}/vits-melo-tts-zh_en/model.onnx" "${MODELS_DIR}/vits-melo-tts-zh_en/tokens.txt" "${MODELS_DIR}/vits-melo-tts-zh_en/lexicon.txt"
