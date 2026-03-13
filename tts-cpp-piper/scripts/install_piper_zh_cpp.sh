#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="/home/nvidia/test-xinfer/test-melo/tts-cpp-piper"
BIN_DIR="${ROOT_DIR}/bin"
MODELS_DIR="${ROOT_DIR}/models"
OUT_DIR="${ROOT_DIR}/out"
PROXY_HOST_PORT="${PROXY_HOST_PORT:-192.168.8.25:10794}"
PIPER_RELEASE="2023.11.14-2"
PIPER_ARCHIVE="piper_linux_aarch64.tar.gz"
VOICE_BASE_URL="https://huggingface.co/rhasspy/piper-voices/resolve/main/zh/zh_CN/huayan/medium"
VOICE_NAME="zh_CN-huayan-medium"

mkdir -p "${BIN_DIR}" "${MODELS_DIR}" "${OUT_DIR}"

export http_proxy="http://${PROXY_HOST_PORT}"
export https_proxy="http://${PROXY_HOST_PORT}"
export all_proxy="socks5://${PROXY_HOST_PORT}"

cd "${BIN_DIR}"
if [ ! -f "${PIPER_ARCHIVE}" ]; then
  wget -c --timeout=30 --tries=5 "https://github.com/rhasspy/piper/releases/download/${PIPER_RELEASE}/${PIPER_ARCHIVE}"
fi
if [ ! -x "${BIN_DIR}/piper/piper" ]; then
  tar xf "${PIPER_ARCHIVE}"
fi

cd "${MODELS_DIR}"
if [ ! -f "${VOICE_NAME}.onnx" ]; then
  wget -c --timeout=30 --tries=5 "${VOICE_BASE_URL}/${VOICE_NAME}.onnx"
fi
if [ ! -f "${VOICE_NAME}.onnx.json" ]; then
  wget -c --timeout=30 --tries=5 "${VOICE_BASE_URL}/${VOICE_NAME}.onnx.json"
fi

ls -lh "${BIN_DIR}/piper/piper" "${MODELS_DIR}/${VOICE_NAME}.onnx" "${MODELS_DIR}/${VOICE_NAME}.onnx.json"
