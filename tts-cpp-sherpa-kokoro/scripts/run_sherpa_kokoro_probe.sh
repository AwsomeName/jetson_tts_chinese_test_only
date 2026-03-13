#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/nvidia/test-xinfer/test-melo/tts-cpp-sherpa-kokoro"
OUT_DIR="${ROOT}/out"
LOG_DIR="${ROOT}/logs"
CONTAINER="sm_robot_debug"
TEXT="${1:-你好，这是 sherpa kokoro 中文可行性测试。}"

mkdir -p "${OUT_DIR}" "${LOG_DIR}"

KOKORO_MODEL="/ltsz/Kokoro-FastAPI/api/src/models/v1_0/kokoro-v1.1-zh.onnx"
KOKORO_VOICES="/ltsz/Kokoro-FastAPI/api/src/models/v1_0/voices-v1.1-zh.bin"
KOKORO_TOKENS="/work/tts-debug/kokoro_tokens.txt"
WAV_OUT="/work/tts-cpp-sherpa-kokoro/out/sherpa_kokoro_zh_probe.wav"

set +e
docker exec "${CONTAINER}" bash -lc "sherpa-onnx-offline-tts --kokoro-model=${KOKORO_MODEL} --kokoro-voices=${KOKORO_VOICES} --kokoro-tokens=${KOKORO_TOKENS} --kokoro-data-dir=/work/tts-cpp-piper/bin/piper/espeak-ng-data --output-filename=${WAV_OUT} \"${TEXT}\"" > "${LOG_DIR}/sherpa_kokoro_probe.log" 2>&1
CODE=$?
set -e

python3 - <<PY
import json
import pathlib

root = pathlib.Path("${ROOT}")
log = (root / "logs/sherpa_kokoro_probe.log").read_text(encoding="utf-8", errors="ignore")
summary = {
    "exit_code": int("${CODE}"),
    "success": int("${CODE}") == 0,
    "log_file": str(root / "logs/sherpa_kokoro_probe.log"),
    "wav_path": str(root / "out/sherpa_kokoro_zh_probe.wav"),
}
(root / "out/sherpa_kokoro_probe.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
print(json.dumps(summary, ensure_ascii=False, indent=2))
print("----- log tail -----")
print("\\n".join(log.strip().splitlines()[-20:]))
PY
