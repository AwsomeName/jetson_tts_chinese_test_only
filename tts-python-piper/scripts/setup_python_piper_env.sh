#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/nvidia/test-xinfer/test-melo/tts-python-piper"
CONTAINER="${CONTAINER:-sm_robot_gpu_debug}"
PROXY_HOST_PORT="${PROXY_HOST_PORT:-192.168.8.25:10794}"

mkdir -p "${ROOT}/logs" "${ROOT}/out" "${ROOT}/models"

docker exec "${CONTAINER}" bash -lc "
set -e
export http_proxy=http://${PROXY_HOST_PORT}
export https_proxy=http://${PROXY_HOST_PORT}
export all_proxy=socks5://${PROXY_HOST_PORT}

mkdir -p /work/tts-python-piper/.mamba
if [ ! -f /work/tts-python-piper/.mamba/micromamba ]; then
  wget -qO- https://micro.mamba.pm/api/micromamba/linux-aarch64/latest | tar -xvj -C /work/tts-python-piper/.mamba --strip-components=1 bin/micromamba
fi

if [ ! -d /work/tts-python-piper/.mamba/envs/piper310 ]; then
  /work/tts-python-piper/.mamba/micromamba create -y -p /work/tts-python-piper/.mamba/envs/piper310 python=3.10 pip
fi

/work/tts-python-piper/.mamba/envs/piper310/bin/pip install -U pip
/work/tts-python-piper/.mamba/envs/piper310/bin/pip install piper-tts==1.4.1
/work/tts-python-piper/.mamba/envs/piper310/bin/pip install g2pw requests unicode_rbnf sentence_stream

/work/tts-python-piper/.mamba/envs/piper310/bin/python -c 'import piper; print(\"piper env ready\")'
chown -R 1000:1000 /work/tts-python-piper
"
