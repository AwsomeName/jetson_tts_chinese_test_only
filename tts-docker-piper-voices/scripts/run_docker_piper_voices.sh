#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/nvidia/test-xinfer/test-melo/tts-docker-piper-voices"
CONTAINER="${CONTAINER:-sm_robot_gpu_debug}"
TEXT="${1:-你好，这是 Docker Piper 中文音色测试。}"
VOICES="${VOICES:-huayan,chaowen,xiao_ya}"

mkdir -p "${ROOT}/logs" "${ROOT}/out"

docker exec "${CONTAINER}" bash -lc "
set +e
P=/work/tts-cpp-piper/bin/piper/piper
IFS=',' read -ra arr <<< \"${VOICES}\"
for v in \"\${arr[@]}\"; do
  echo \"${TEXT}\" | \$P \
    --model /work/tts-cpp-piper/models/zh_CN-\${v}-medium.onnx \
    --config /work/tts-cpp-piper/models/zh_CN-\${v}-medium.onnx.json \
    --output_file /work/tts-docker-piper-voices/out/zh_\${v}.wav \
    > /work/tts-docker-piper-voices/logs/zh_\${v}.log 2>&1
  echo \$? > /work/tts-docker-piper-voices/logs/zh_\${v}.exit_code
done
chown -R 1000:1000 /work/tts-docker-piper-voices
exit 0
"

python3 - <<PY
import json
import pathlib
import re

root = pathlib.Path("${ROOT}")
voices = "${VOICES}".split(",")
pat = re.compile(r"Real-time factor:\\s*([0-9.]+) \\(infer=([0-9.]+) sec, audio=([0-9.]+) sec\\)")
results = []
for v in voices:
    log_path = root / "logs" / f"zh_{v}.log"
    exit_path = root / "logs" / f"zh_{v}.exit_code"
    wav_path = root / "out" / f"zh_{v}.wav"
    log = log_path.read_text(encoding="utf-8", errors="ignore") if log_path.exists() else ""
    exit_code = int(exit_path.read_text().strip()) if exit_path.exists() else None
    m = pat.search(log)
    results.append({
        "voice": v,
        "exit_code": exit_code,
        "success": (exit_code == 0) and (m is not None),
        "inference_rtf": float(m.group(1)) if m else None,
        "infer_seconds": float(m.group(2)) if m else None,
        "audio_seconds": float(m.group(3)) if m else None,
        "wav_path": str(wav_path),
        "log_path": str(log_path),
        "log_tail": log.strip().splitlines()[-5:],
    })

summary = {"container": "${CONTAINER}", "text": "${TEXT}", "voices": results}
(root / "out" / "docker_piper_voices_bench.json").write_text(
    json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8"
)
print(json.dumps(summary, ensure_ascii=False, indent=2))
PY
