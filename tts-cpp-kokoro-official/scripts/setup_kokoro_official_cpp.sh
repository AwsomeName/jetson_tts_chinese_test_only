#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/nvidia/test-xinfer/test-melo/tts-cpp-kokoro-official"
MODELS_DIR="${ROOT}/models"
CONTAINER="sm_robot_debug"
IMAGE="sm_robot:v1.1"
PROXY_HOST_PORT="${PROXY_HOST_PORT:-192.168.8.25:10794}"

mkdir -p "${MODELS_DIR}" "${ROOT}/out" "${ROOT}/logs"

if ! docker ps --format '{{.Names}}' | grep -qx "${CONTAINER}"; then
  docker rm -f "${CONTAINER}" >/dev/null 2>&1 || true
  docker run -d --name "${CONTAINER}" --entrypoint bash \
    -v /home/nvidia/test-xinfer/test-melo:/work \
    "${IMAGE}" -lc 'sleep infinity' >/dev/null
fi

docker exec "${CONTAINER}" bash -lc "command -v sherpa-onnx-offline-tts >/dev/null"

cd "${MODELS_DIR}"
if [ ! -d "${MODELS_DIR}/kokoro-multi-lang-v1_1" ] && [ ! -d "${MODELS_DIR}/kokoro-multi-lang-v1_0" ]; then
  export http_proxy="http://${PROXY_HOST_PORT}"
  export https_proxy="http://${PROXY_HOST_PORT}"
  export all_proxy="socks5://${PROXY_HOST_PORT}"

  CANDIDATES=(
    "https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/kokoro-multi-lang-v1_1.tar.bz2"
    "https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/kokoro-multi-lang-v1_0.tar.bz2"
    "https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/sherpa-onnx-kokoro-multi-lang-v1_1.tar.bz2"
    "https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models/sherpa-onnx-kokoro-multi-lang-v1_0.tar.bz2"
  )

  OK=0
  for url in "${CANDIDATES[@]}"; do
    f="$(basename "${url}")"
    if wget -q --spider "${url}"; then
      wget -c --timeout=30 --tries=5 "${url}"
      tar xf "${f}"
      OK=1
      break
    fi
  done

  if [ "${OK}" -ne 1 ]; then
    echo "未找到可下载的官方 kokoro multi-lang 模型包"
    exit 1
  fi
fi

find "${MODELS_DIR}" -maxdepth 2 -type f | grep -E 'onnx$|voices.*bin$|tokens.*txt$|lexicon.*txt$' | sort | sed -n '1,200p'
