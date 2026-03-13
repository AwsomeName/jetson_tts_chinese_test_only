#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/nvidia/test-xinfer/test-melo/tts-gpu-sherpa-onnx-zh"
CONTAINER="${CONTAINER:-sm_robot_gpu_debug}"
PROXY_HOST_PORT="${PROXY_HOST_PORT:-192.168.8.25:10794}"

mkdir -p "${ROOT}/logs" "${ROOT}/out" "${ROOT}/models"

docker exec "${CONTAINER}" bash -lc "set -e
export http_proxy=http://${PROXY_HOST_PORT}
export https_proxy=http://${PROXY_HOST_PORT}
export all_proxy=socks5://${PROXY_HOST_PORT}

if [ ! -d /work/tts-gpu-sherpa-onnx-zh/sherpa-onnx-src/.git ]; then
  rm -rf /work/tts-gpu-sherpa-onnx-zh/sherpa-onnx-src
  git clone --depth 1 https://github.com/k2-fsa/sherpa-onnx /work/tts-gpu-sherpa-onnx-zh/sherpa-onnx-src
fi

cd /work/tts-gpu-sherpa-onnx-zh/sherpa-onnx-src
git submodule update --init --recursive

mkdir -p /work/tts-gpu-sherpa-onnx-zh/sherpa-onnx-src/build-gpu
cd /work/tts-gpu-sherpa-onnx-zh/sherpa-onnx-src/build-gpu

cmake -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DSHERPA_ONNX_ENABLE_GPU=ON \
  -DSHERPA_ONNX_LINUX_ARM64_GPU_ONNXRUNTIME_VERSION=1.16.0 \
  -DBUILD_SHARED_LIBS=ON \
  -DSHERPA_ONNX_ENABLE_BINARY=ON \
  ..

ninja sherpa-onnx-offline-tts

./bin/sherpa-onnx-offline-tts --help >/dev/null
echo built:/work/tts-gpu-sherpa-onnx-zh/sherpa-onnx-src/build-gpu/bin/sherpa-onnx-offline-tts
" > "${ROOT}/logs/build_gpu_sherpa_tts.log" 2>&1

tail -n 40 "${ROOT}/logs/build_gpu_sherpa_tts.log"
