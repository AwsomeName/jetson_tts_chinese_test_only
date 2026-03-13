#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/nvidia/test-xinfer/test-melo/tts-cpp-kokoro-official"
CONTAINER="sm_robot_debug"
TEXT="${1:-你好，这是官方 kokoro cpp onnx 中文探测。}"
NUM_THREADS="${NUM_THREADS:-6}"
MODELS_DIR="${ROOT}/models"
OUT_DIR="${ROOT}/out"
LOG_DIR="${ROOT}/logs"

mkdir -p "${OUT_DIR}" "${LOG_DIR}"

MODEL_DIR=""
if [ -d "${MODELS_DIR}/kokoro-multi-lang-v1_1" ]; then
  MODEL_DIR="${MODELS_DIR}/kokoro-multi-lang-v1_1"
elif [ -d "${MODELS_DIR}/kokoro-multi-lang-v1_0" ]; then
  MODEL_DIR="${MODELS_DIR}/kokoro-multi-lang-v1_0"
else
  echo "未找到模型目录，请先执行 setup_kokoro_official_cpp.sh"
  exit 1
fi

MODEL_FILE="$(find "${MODEL_DIR}" -maxdepth 1 -type f -name '*.onnx' | head -n 1)"
VOICES_FILE="$(find "${MODEL_DIR}" -maxdepth 1 -type f | grep -E 'voices.*.bin$' | head -n 1)"
TOKENS_FILE="$(find "${MODEL_DIR}" -maxdepth 1 -type f | grep -E 'tokens.*.txt$' | head -n 1)"
LEXICON_FILES="$(find "${MODEL_DIR}" -maxdepth 1 -type f | grep -E 'lexicon.*.txt$' | paste -sd, - || true)"

if [ -z "${MODEL_FILE}" ] || [ -z "${VOICES_FILE}" ] || [ -z "${TOKENS_FILE}" ]; then
  echo "模型文件不完整: model/voices/tokens 缺失"
  exit 1
fi

MODEL_IN_CONTAINER="${MODEL_FILE/\/home\/nvidia\/test-xinfer\/test-melo/\/work}"
VOICES_IN_CONTAINER="${VOICES_FILE/\/home\/nvidia\/test-xinfer\/test-melo/\/work}"
TOKENS_IN_CONTAINER="${TOKENS_FILE/\/home\/nvidia\/test-xinfer\/test-melo/\/work}"
MODEL_DIR_IN_CONTAINER="${MODEL_DIR/\/home\/nvidia\/test-xinfer\/test-melo/\/work}"
OUT_WAV_IN_CONTAINER="/work/tts-cpp-kokoro-official/out/kokoro_official_probe.wav"
LOG_FILE="${LOG_DIR}/kokoro_official_probe.log"

CMD="sherpa-onnx-offline-tts --num-threads=${NUM_THREADS} --kokoro-model=${MODEL_IN_CONTAINER} --kokoro-voices=${VOICES_IN_CONTAINER} --kokoro-tokens=${TOKENS_IN_CONTAINER} --kokoro-data-dir=/work/tts-cpp-piper/bin/piper/espeak-ng-data --kokoro-dict-dir=/work/tts-debug/models/vits-melo-tts-zh_en/dict"
if [ -n "${LEXICON_FILES}" ]; then
  LEXICON_IN_CONTAINER="${MODEL_DIR_IN_CONTAINER}/lexicon-us-en.txt,${MODEL_DIR_IN_CONTAINER}/lexicon-gb-en.txt,${MODEL_DIR_IN_CONTAINER}/lexicon-zh.txt"
  CMD="${CMD} --kokoro-lexicon=${LEXICON_IN_CONTAINER}"
fi
CMD="${CMD} --output-filename=${OUT_WAV_IN_CONTAINER} \"${TEXT}\""

set +e
docker exec "${CONTAINER}" bash -lc "${CMD}" > "${LOG_FILE}" 2>&1
CODE=$?
set -e

python3 - <<PY
import json
import pathlib
import re

root = pathlib.Path("${ROOT}")
log = (root / "logs/kokoro_official_probe.log").read_text(encoding="utf-8", errors="ignore")
rtf = None
m = re.search(r"Real-time factor \(RTF\):\s*([0-9.]+)/([0-9.]+)\s*=\s*([0-9.]+)", log)
if m:
    rtf = float(m.group(3))
summary = {
    "exit_code": int("${CODE}"),
    "success": int("${CODE}") == 0,
    "num_threads": int("${NUM_THREADS}"),
    "inference_rtf": rtf,
    "model_dir": "${MODEL_DIR}",
    "log_file": str(root / "logs/kokoro_official_probe.log"),
    "wav_path": str(root / "out/kokoro_official_probe.wav"),
}
(root / "out/kokoro_official_probe.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
print(json.dumps(summary, ensure_ascii=False, indent=2))
print("----- log tail -----")
print("\\n".join(log.strip().splitlines()[-30:]))
PY
