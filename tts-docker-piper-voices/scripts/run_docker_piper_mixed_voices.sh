#!/usr/bin/env bash
set -euo pipefail

ROOT="/home/nvidia/test-xinfer/test-melo/tts-docker-piper-voices"
CONTAINER="${CONTAINER:-sm_robot_gpu_debug}"
TEXT="${1:-你好，这是 Docker Piper 混合音色测试。}"

mkdir -p "${ROOT}/logs" "${ROOT}/out"

docker exec "${CONTAINER}" bash -lc "
set +e
P=/work/tts-cpp-piper/bin/piper/piper

run_one() {
  name=\"\$1\"
  model=\"\$2\"
  config=\"\$3\"
  echo \"${TEXT}\" | \$P --model \"\$model\" --config \"\$config\" --output_file \"/work/tts-docker-piper-voices/out/\${name}.wav\" > \"/work/tts-docker-piper-voices/logs/\${name}.log\" 2>&1
  echo \$? > \"/work/tts-docker-piper-voices/logs/\${name}.exit_code\"
}

run_one zh_huayan_medium /work/tts-cpp-piper/models/zh_CN-huayan-medium.onnx /work/tts-cpp-piper/models/zh_CN-huayan-medium.onnx.json
run_one zh_huayan_x_low /work/tts-cpp-piper/models/zh_CN-huayan-x_low.onnx /work/tts-cpp-piper/models/zh_CN-huayan-x_low.onnx.json
run_one zh_chaowen_medium /work/tts-cpp-piper/models/zh_CN-chaowen-medium.onnx /work/tts-cpp-piper/models/zh_CN-chaowen-medium.onnx.json
run_one zh_xiao_ya_medium /work/tts-cpp-piper/models/zh_CN-xiao_ya-medium.onnx /work/tts-cpp-piper/models/zh_CN-xiao_ya-medium.onnx.json

chown -R 1000:1000 /work/tts-docker-piper-voices
exit 0
"

python3 - <<PY
import json
import pathlib
import re

root = pathlib.Path("${ROOT}")
names = ["zh_huayan_medium", "zh_huayan_x_low", "zh_chaowen_medium", "zh_xiao_ya_medium"]
pat = re.compile(r"Real-time factor:\\s*([0-9.]+) \\(infer=([0-9.]+) sec, audio=([0-9.]+) sec\\)")
rows = []
for n in names:
    log_path = root / "logs" / f"{n}.log"
    exit_path = root / "logs" / f"{n}.exit_code"
    wav_path = root / "out" / f"{n}.wav"
    log = log_path.read_text(encoding="utf-8", errors="ignore") if log_path.exists() else ""
    exit_code = int(exit_path.read_text().strip()) if exit_path.exists() else None
    m = pat.search(log)
    rows.append({
        "name": n,
        "exit_code": exit_code,
        "success": (exit_code == 0) and (m is not None),
        "inference_rtf": float(m.group(1)) if m else None,
        "infer_seconds": float(m.group(2)) if m else None,
        "audio_seconds": float(m.group(3)) if m else None,
        "wav_path": str(wav_path),
        "log_path": str(log_path),
        "log_tail": log.strip().splitlines()[-5:],
    })

summary = {"container": "${CONTAINER}", "text": "${TEXT}", "voices": rows}
(root / "out" / "docker_piper_mixed_voices_bench.json").write_text(
    json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8"
)
print(json.dumps(summary, ensure_ascii=False, indent=2))
PY
