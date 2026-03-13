#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/nvidia/test-xinfer/test-melo/tts-gpu-sherpa-onnx-zh"
CONTAINER="${CONTAINER:-sm_robot_gpu_debug}"
TEXT="${1:-你好，这是 Jetson GPU ONNX 中文 TTS 测试。}"
NUM_THREADS="${NUM_THREADS:-4}"

mkdir -p "${ROOT}/logs" "${ROOT}/out" "${ROOT}/models"

if [ ! -d "${ROOT}/models/vits-melo-tts-zh_en" ]; then
  cp -a /home/nvidia/test-xinfer/test-melo/tts-debug/models/vits-melo-tts-zh_en "${ROOT}/models/"
fi

set +e
docker exec "${CONTAINER}" bash -lc "
set -e
B=/work/tts-gpu-sherpa-onnx-zh/sherpa-onnx-src/build-gpu/bin/sherpa-onnx-offline-tts
\$B --provider=cuda --num-threads=${NUM_THREADS} \
  --vits-model=/work/tts-gpu-sherpa-onnx-zh/models/vits-melo-tts-zh_en/model.onnx \
  --vits-lexicon=/work/tts-gpu-sherpa-onnx-zh/models/vits-melo-tts-zh_en/lexicon.txt \
  --vits-tokens=/work/tts-gpu-sherpa-onnx-zh/models/vits-melo-tts-zh_en/tokens.txt \
  --vits-dict-dir=/work/tts-gpu-sherpa-onnx-zh/models/vits-melo-tts-zh_en/dict \
  --output-filename=/work/tts-gpu-sherpa-onnx-zh/out/sherpa_gpu_zh_probe.wav \
  \"${TEXT}\"
" > "${ROOT}/logs/gpu_probe.log" 2>&1
CODE=$?
set -e

python3 - <<PY
import json, pathlib, re
root = pathlib.Path("${ROOT}")
log = (root / "logs/gpu_probe.log").read_text(encoding="utf-8", errors="ignore")
rtf = None
m = re.search(r"Real-time factor \(RTF\):\s*([0-9.]+)/([0-9.]+)\s*=\s*([0-9.]+)", log)
if m:
    rtf = float(m.group(3))
summary = {
  "exit_code": int("${CODE}"),
  "success": int("${CODE}") == 0,
  "num_threads": int("${NUM_THREADS}"),
  "inference_rtf": rtf,
  "wav_path": str(root / "out/sherpa_gpu_zh_probe.wav"),
  "log_file": str(root / "logs/gpu_probe.log"),
}
(root / "out/gpu_probe_result.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
print(json.dumps(summary, ensure_ascii=False, indent=2))
print("----- log tail -----")
print("\\n".join(log.strip().splitlines()[-25:]))
PY
