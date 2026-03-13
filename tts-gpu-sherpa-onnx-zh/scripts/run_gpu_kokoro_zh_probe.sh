#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/nvidia/test-xinfer/test-melo/tts-gpu-sherpa-onnx-zh"
CONTAINER="${CONTAINER:-sm_robot_gpu_debug}"
TEXT="${1:-你好，这是 Jetson GPU Kokoro 中文测试。}"
NUM_THREADS="${NUM_THREADS:-4}"

mkdir -p "${ROOT}/logs" "${ROOT}/out"

set +e
docker exec "${CONTAINER}" bash -lc "
set -e
B=/work/tts-gpu-sherpa-onnx-zh/sherpa-onnx-src/build-gpu/bin/sherpa-onnx-offline-tts
\$B --provider=cuda --num-threads=${NUM_THREADS} \
  --kokoro-model=/work/tts-cpp-kokoro-official/models/kokoro-multi-lang-v1_1/model.onnx \
  --kokoro-voices=/work/tts-cpp-kokoro-official/models/kokoro-multi-lang-v1_1/voices.bin \
  --kokoro-tokens=/work/tts-cpp-kokoro-official/models/kokoro-multi-lang-v1_1/tokens.txt \
  --kokoro-data-dir=/work/tts-cpp-piper/bin/piper/espeak-ng-data \
  --kokoro-lexicon=/work/tts-cpp-kokoro-official/models/kokoro-multi-lang-v1_1/lexicon-us-en.txt,/work/tts-cpp-kokoro-official/models/kokoro-multi-lang-v1_1/lexicon-gb-en.txt,/work/tts-cpp-kokoro-official/models/kokoro-multi-lang-v1_1/lexicon-zh.txt \
  --output-filename=/work/tts-gpu-sherpa-onnx-zh/out/sherpa_gpu_kokoro_zh.wav \
  \"${TEXT}\"
" > "${ROOT}/logs/gpu_kokoro_probe.log" 2>&1
CODE=$?
set -e

python3 - <<PY
import json
import pathlib
import re

root = pathlib.Path("${ROOT}")
log = (root / "logs/gpu_kokoro_probe.log").read_text(encoding="utf-8", errors="ignore")
rtf = None
m = re.search(r"Real-time factor \(RTF\):\s*([0-9.]+)/([0-9.]+)\s*=\s*([0-9.]+)", log)
if m:
    rtf = float(m.group(3))
summary = {
  "exit_code": int("${CODE}"),
  "success": int("${CODE}") == 0,
  "num_threads": int("${NUM_THREADS}"),
  "inference_rtf": rtf,
  "wav_path": str(root / "out/sherpa_gpu_kokoro_zh.wav"),
  "log_file": str(root / "logs/gpu_kokoro_probe.log"),
}
(root / "out/gpu_kokoro_probe_result.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
print(json.dumps(summary, ensure_ascii=False, indent=2))
print("----- log tail -----")
print("\\n".join(log.strip().splitlines()[-20:]))
PY
