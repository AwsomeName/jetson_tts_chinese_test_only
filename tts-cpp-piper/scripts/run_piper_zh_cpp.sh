#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="/home/nvidia/test-xinfer/test-melo/tts-cpp-piper"
PIPER_BIN="${ROOT_DIR}/bin/piper/piper"
MODEL="${ROOT_DIR}/models/zh_CN-huayan-medium.onnx"
CONFIG="${ROOT_DIR}/models/zh_CN-huayan-medium.onnx.json"
OUT_WAV="${ROOT_DIR}/out/zh_piper.wav"
TEXT="${1:-你好，这是一个 cpp onnx 中文语音测试。}"

if [ ! -x "${PIPER_BIN}" ] || [ ! -f "${MODEL}" ] || [ ! -f "${CONFIG}" ]; then
  echo "请先执行: ${ROOT_DIR}/scripts/install_piper_zh_cpp.sh"
  exit 1
fi

LOG_FILE="$(mktemp)"
printf '%s\n' "${TEXT}" | "${PIPER_BIN}" --model "${MODEL}" --config "${CONFIG}" --output_file "${OUT_WAV}" 2>&1 | tee "${LOG_FILE}"

python3 - <<PY
import json
import re
from pathlib import Path

root = Path("${ROOT_DIR}")
log_text = Path("${LOG_FILE}").read_text(encoding="utf-8", errors="ignore")
m = re.search(r"Real-time factor:\s*([0-9.]+)\s*\\(infer=([0-9.]+)\s*sec,\s*audio=([0-9.]+)\s*sec\\)", log_text)
if not m:
    raise SystemExit("未从日志中解析到推理实时率")
rtf = float(m.group(1))
infer_sec = float(m.group(2))
audio_sec = float(m.group(3))
result = {
    "inference_rtf": rtf,
    "inference_elapsed_seconds": infer_sec,
    "audio_duration_seconds": audio_sec,
    "output_wav": str(root / "out/zh_piper.wav"),
}
out_json = root / "out/zh_piper_rtf.json"
out_json.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
print(out_json)
PY

rm -f "${LOG_FILE}"
ls -lh "${OUT_WAV}" "${ROOT_DIR}/out/zh_piper_rtf.json"
