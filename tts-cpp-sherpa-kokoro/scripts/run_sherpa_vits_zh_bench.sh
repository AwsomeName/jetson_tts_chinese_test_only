#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/nvidia/test-xinfer/test-melo/tts-cpp-sherpa-kokoro"
MODELS_DIR="${ROOT}/models/vits-melo-tts-zh_en"
OUT_DIR="${ROOT}/out"
LOG_DIR="${ROOT}/logs"
CONTAINER="sm_robot_debug"
RUNS="${RUNS:-3}"
TEXT="${1:-你好，这是 sherpa cpp 中文 vits 压测。}"

mkdir -p "${OUT_DIR}" "${LOG_DIR}"

python3 - <<PY
import json
import pathlib
import re
import statistics
import subprocess

root = pathlib.Path("${ROOT}")
runs = int("${RUNS}")
text = "${TEXT}"
container = "${CONTAINER}"
container_root = pathlib.Path("/work/tts-cpp-sherpa-kokoro")
model = container_root / "models/vits-melo-tts-zh_en/model.onnx"
lexicon = container_root / "models/vits-melo-tts-zh_en/lexicon.txt"
tokens = container_root / "models/vits-melo-tts-zh_en/tokens.txt"
dict_dir = container_root / "models/vits-melo-tts-zh_en/dict"
out_dir = root / "out"
log_dir = root / "logs"

rtf_re = re.compile(r"Real-time factor \\(RTF\\):\\s*([0-9.]+)/([0-9.]+)\\s*=\\s*([0-9.]+)")
elapsed_re = re.compile(r"Elapsed seconds:\\s*([0-9.]+)")
audio_re = re.compile(r"Audio duration:\\s*([0-9.]+)")

results = []
for i in range(1, runs + 1):
    wav = container_root / f"out/sherpa_vits_zh_run{i}.wav"
    cmd = [
        "docker", "exec", container, "bash", "-lc",
        " ".join([
            "sherpa-onnx-offline-tts",
            f"--vits-model={model}",
            f"--vits-lexicon={lexicon}",
            f"--vits-tokens={tokens}",
            f"--vits-dict-dir={dict_dir}",
            f"--output-filename={wav}",
            f"\"{text}\"",
        ]),
    ]
    p = subprocess.run(cmd, text=True, capture_output=True, check=True)
    logs = p.stdout + "\n" + p.stderr
    (log_dir / f"sherpa_vits_zh_run{i}.log").write_text(logs, encoding="utf-8")

    rtf_m = rtf_re.search(logs)
    elapsed_m = elapsed_re.search(logs)
    audio_m = audio_re.search(logs)
    if not (rtf_m and elapsed_m and audio_m):
        raise RuntimeError(f"failed to parse run {i} logs")

    result = {
        "run": i,
        "inference_rtf": float(rtf_m.group(3)),
        "inference_elapsed_seconds": float(elapsed_m.group(1)),
        "audio_duration_seconds": float(audio_m.group(1)),
        "wav": str((out_dir / f"sherpa_vits_zh_run{i}.wav")),
    }
    results.append(result)

summary = {
    "runs": results,
    "avg_rtf": statistics.mean(x["inference_rtf"] for x in results),
    "best_rtf": min(x["inference_rtf"] for x in results),
    "worst_rtf": max(x["inference_rtf"] for x in results),
}

(out_dir / "sherpa_vits_zh_bench.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
print(json.dumps(summary, ensure_ascii=False, indent=2))
PY
