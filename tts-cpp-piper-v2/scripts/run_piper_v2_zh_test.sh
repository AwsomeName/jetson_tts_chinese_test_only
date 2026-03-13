#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/nvidia/test-xinfer/test-melo/tts-cpp-piper-v2"
CONTAINER="${CONTAINER:-sm_robot_gpu_debug}"
VOICE="${1:-huayan}"
TEXT="${2:-你好，这是新版 Piper 中文音色测试。}"

set +e
docker exec "${CONTAINER}" bash -lc "
set -e
mkdir -p /work/tts-cpp-piper-v2/out
B=/work/tts-cpp-piper-v2/piper-src/build/piper
echo \"${TEXT}\" | \$B \
  --model /work/tts-cpp-piper/models/zh_CN-${VOICE}-medium.onnx \
  --config /work/tts-cpp-piper/models/zh_CN-${VOICE}-medium.onnx.json \
  --espeak_data /work/tts-cpp-piper-v2/piper-src/build/pi/share/espeak-ng-data \
  --output_file /work/tts-cpp-piper-v2/out/zh_${VOICE}_v2.wav > /work/tts-cpp-piper-v2/out/zh_${VOICE}_v2.log 2>&1
"
CODE=$?
set -e
docker exec "${CONTAINER}" bash -lc "chown -R 1000:1000 /work/tts-cpp-piper-v2/out"

python3 - <<PY
import json
import pathlib
import re

voice = "${VOICE}"
root = pathlib.Path("${ROOT}")
log_path = root / "out" / f"zh_{voice}_v2.log"
log = log_path.read_text(encoding="utf-8", errors="ignore")
m = re.search(r"Real-time factor:\\s*([0-9.]+) \\(infer=([0-9.]+) sec, audio=([0-9.]+) sec\\)", log)
summary = {
  "voice": voice,
  "exit_code": int("${CODE}"),
  "success": int("${CODE}") == 0 and m is not None,
  "inference_rtf": float(m.group(1)) if m else None,
  "infer_seconds": float(m.group(2)) if m else None,
  "audio_seconds": float(m.group(3)) if m else None,
  "wav_path": str(root / "out" / f"zh_{voice}_v2.wav"),
  "log_path": str(log_path),
}
(root / "out" / f"zh_{voice}_v2_result.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
print(json.dumps(summary, ensure_ascii=False, indent=2))
print("----- log tail -----")
print("\\n".join(log.strip().splitlines()[-20:]))
PY
