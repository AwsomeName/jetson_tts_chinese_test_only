# Jetson 中文 TTS 可复现安装与验证总文档

本文档把当前已经落地并验证过的工程统一整理为一份可复现手册。

工作目录：
- `/home/nvidia/test-xinfer/test-melo`

---

## 1. 环境前提

### 1.1 硬件与系统
- Jetson（aarch64）
- JetPack/L4T: R35.x（当前环境为 R35.5.0）

### 1.2 基础依赖
- `docker`
- `git`
- `python3`
- 可联网（若需要代理，使用 `192.168.8.25:10794`）

### 1.3 建议性能模式
```bash
nvpmodel -q
sudo nvpmodel -m 0
sudo jetson_clocks
nvpmodel -q
```

---

## 2. 目录总览

- Piper C++ 中文方案（当前主推）
  - `/home/nvidia/test-xinfer/test-melo/tts-cpp-piper`
- Sherpa/Kokoro CPU 试验
  - `/home/nvidia/test-xinfer/test-melo/tts-cpp-sherpa-kokoro`
- 官方 Kokoro CPU 试验
  - `/home/nvidia/test-xinfer/test-melo/tts-cpp-kokoro-official`
- Sherpa GPU 中文试验
  - `/home/nvidia/test-xinfer/test-melo/tts-gpu-sherpa-onnx-zh`
- Piper 新版兼容音色尝试
  - `/home/nvidia/test-xinfer/test-melo/tts-cpp-piper-v2`
- Docker 方式 Piper 多音色压测
  - `/home/nvidia/test-xinfer/test-melo/tts-docker-piper-voices`

---

## 3. 方案 A：Piper C++ ONNX 中文（推荐主线）

参考文档：
- `tts-cpp-piper/README_REPRO_CN.md`

### 3.1 安装
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-cpp-piper/scripts/install_piper_zh_cpp.sh
PROXY_HOST_PORT=192.168.8.25:10794 tts-cpp-piper/scripts/install_piper_zh_cpp.sh
```

### 3.2 运行
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-cpp-piper/scripts/run_piper_zh_cpp.sh
tts-cpp-piper/scripts/run_piper_zh_cpp.sh "你好，这是一个 cpp onnx 中文语音测试。"
```

### 3.3 输出
- 音频：`tts-cpp-piper/out/zh_piper.wav`
- 指标：`tts-cpp-piper/out/zh_piper_rtf.json`

### 3.4 说明
- `inference_rtf < 1` 表示快于实时
- 目前稳定表现：MAXN 下约 1.2~1.5（已验证）

---

## 4. 方案 B：Sherpa/Kokoro CPU 试验（对照用）

参考文档：
- `tts-cpp-sherpa-kokoro/README_CN.md`
- `tts-cpp-kokoro-official/README_CN.md`

### 4.1 Sherpa + VITS（CPU）
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-cpp-sherpa-kokoro/scripts/setup_sherpa_cpp_zh.sh
PROXY_HOST_PORT=192.168.8.25:10794 tts-cpp-sherpa-kokoro/scripts/setup_sherpa_cpp_zh.sh

chmod +x tts-cpp-sherpa-kokoro/scripts/run_sherpa_vits_zh_bench.sh
RUNS=3 tts-cpp-sherpa-kokoro/scripts/run_sherpa_vits_zh_bench.sh "你好，这是 sherpa cpp 中文 vits 压测。"
```

### 4.2 官方 Kokoro（CPU）
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-cpp-kokoro-official/scripts/setup_kokoro_official_cpp.sh
PROXY_HOST_PORT=192.168.8.25:10794 tts-cpp-kokoro-official/scripts/setup_kokoro_official_cpp.sh

chmod +x tts-cpp-kokoro-official/scripts/run_kokoro_official_cpp_probe.sh
NUM_THREADS=6 tts-cpp-kokoro-official/scripts/run_kokoro_official_cpp_probe.sh "你好，这是官方 kokoro cpp onnx 中文探测。"
```

---

## 5. 方案 C：Sherpa GPU + Kokoro 中文（已跑通）

参考文档：
- `tts-gpu-sherpa-onnx-zh/README_CN.md`

### 5.1 准备 GPU 容器
```bash
docker rm -f sm_robot_gpu_debug >/dev/null 2>&1 || true
docker run -d --name sm_robot_gpu_debug \
  --runtime nvidia \
  --network host \
  --entrypoint bash \
  -v /home/nvidia/test-xinfer/test-melo:/work \
  -v /home/nvidia/ltsz_robot_tts:/ltsz \
  sm_robot:v1.1 -lc "sleep infinity"
```

### 5.2 构建 GPU 版 sherpa-onnx-offline-tts
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-gpu-sherpa-onnx-zh/scripts/build_gpu_sherpa_tts.sh
CONTAINER=sm_robot_gpu_debug PROXY_HOST_PORT=192.168.8.25:10794 \
  tts-gpu-sherpa-onnx-zh/scripts/build_gpu_sherpa_tts.sh
```

### 5.3 运行 GPU Kokoro 中文探测
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-gpu-sherpa-onnx-zh/scripts/run_gpu_kokoro_zh_probe.sh
CONTAINER=sm_robot_gpu_debug NUM_THREADS=4 \
  tts-gpu-sherpa-onnx-zh/scripts/run_gpu_kokoro_zh_probe.sh "你好，这是 Jetson GPU Kokoro 中文测试。"
```

### 5.4 输出
- 结果：`tts-gpu-sherpa-onnx-zh/out/gpu_kokoro_probe_result.json`
- 日志：`tts-gpu-sherpa-onnx-zh/logs/gpu_kokoro_probe.log`
- 音频：`tts-gpu-sherpa-onnx-zh/out/sherpa_gpu_kokoro_zh.wav`

### 5.5 线程与 warmup（建议）
- 推荐线程：`NUM_THREADS=4`
- 已有基准：
  - `tts-gpu-sherpa-onnx-zh/out/gpu_kokoro_threads_bench.json`
  - `tts-gpu-sherpa-onnx-zh/out/gpu_kokoro_warmup_bench.json`

---

## 6. 一键验证清单

在项目根目录执行：
```bash
cd /home/nvidia/test-xinfer/test-melo

test -f tts-cpp-piper/out/zh_piper.wav && echo "[OK] Piper wav"
test -f tts-cpp-piper/out/zh_piper_rtf.json && echo "[OK] Piper rtf"

test -f tts-gpu-sherpa-onnx-zh/out/sherpa_gpu_kokoro_zh.wav && echo "[OK] GPU Kokoro wav"
test -f tts-gpu-sherpa-onnx-zh/out/gpu_kokoro_probe_result.json && echo "[OK] GPU Kokoro result"
```

---

## 7. 方案 D：Piper 新版兼容音色尝试（chaowen/xiao_ya）

参考文档：
- `tts-cpp-piper-v2/README_CN.md`

```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-cpp-piper-v2/scripts/build_piper_v2_cpp.sh
CONTAINER=sm_robot_gpu_debug PROXY_HOST_PORT=192.168.8.25:10794 \
  tts-cpp-piper-v2/scripts/build_piper_v2_cpp.sh

chmod +x tts-cpp-piper-v2/scripts/run_piper_v2_zh_test.sh
CONTAINER=sm_robot_gpu_debug tts-cpp-piper-v2/scripts/run_piper_v2_zh_test.sh huayan "你好，这是 huayan 测试。"
CONTAINER=sm_robot_gpu_debug tts-cpp-piper-v2/scripts/run_piper_v2_zh_test.sh chaowen "你好，这是 chaowen 测试。"
CONTAINER=sm_robot_gpu_debug tts-cpp-piper-v2/scripts/run_piper_v2_zh_test.sh xiao_ya "你好，这是 xiao_ya 测试。"
```

当前实测：
- `huayan` 可跑（并且可到低 RTF）
- 已尝试 `phoneme_type=pinyin` 兼容补丁
- `chaowen/xiao_ya` 仍未跑通，当前表现为 `std::bad_alloc`（推理阶段）

---

## 8. 方案 E：Docker 方式 Piper 多音色压测

参考文档：
- `tts-docker-piper-voices/README_CN.md`

```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-docker-piper-voices/scripts/run_docker_piper_mixed_voices.sh
CONTAINER=sm_robot_gpu_debug \
  tts-docker-piper-voices/scripts/run_docker_piper_mixed_voices.sh "你好，这是 Docker Piper 混合音色测试。"
```

输出：
- `tts-docker-piper-voices/out/docker_piper_mixed_voices_bench.json`

---

## 9. 方案 F：Python 环境 Piper 多音色推理

参考文档：
- `tts-python-piper/README_CN.md`

```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-python-piper/scripts/setup_python_piper_env.sh
CONTAINER=sm_robot_gpu_debug PROXY_HOST_PORT=192.168.8.25:10794 \
  tts-python-piper/scripts/setup_python_piper_env.sh

chmod +x tts-python-piper/scripts/run_python_piper_voices.sh
CONTAINER=sm_robot_gpu_debug PROXY_HOST_PORT=192.168.8.25:10794 \
  tts-python-piper/scripts/run_python_piper_voices.sh
```

输出：
- `tts-python-piper/out/python_piper_voices_bench.json`

---

## 10. 当前结论（便于选型）

- 若目标是稳定、可复现、工程简单：
  - 优先用 `tts-cpp-piper`
- 若目标是继续探索 GPU 路线：
  - 用 `tts-gpu-sherpa-onnx-zh` 的 Kokoro 路线
- RTF 解释：
  - `RTF = 推理耗时 / 音频时长`
  - `RTF < 1` 快于实时，`RTF > 1` 慢于实时
