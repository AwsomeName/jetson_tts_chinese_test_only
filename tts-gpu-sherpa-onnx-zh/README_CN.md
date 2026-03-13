# Jetson GPU ONNX 中文 TTS 试验（Sherpa）

目录: `/home/nvidia/test-xinfer/test-melo/tts-gpu-sherpa-onnx-zh`

## 1) 构建 GPU 版 sherpa-onnx-offline-tts
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-gpu-sherpa-onnx-zh/scripts/build_gpu_sherpa_tts.sh
PROXY_HOST_PORT=192.168.8.25:10794 tts-gpu-sherpa-onnx-zh/scripts/build_gpu_sherpa_tts.sh
```

## 2) 运行中文 GPU 探测
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-gpu-sherpa-onnx-zh/scripts/run_gpu_zh_probe.sh
NUM_THREADS=4 tts-gpu-sherpa-onnx-zh/scripts/run_gpu_zh_probe.sh "你好，这是 Jetson GPU ONNX 中文 TTS 测试。"
```

输出:
- `out/gpu_probe_result.json`
- `logs/gpu_probe.log`
- 若成功则输出 `out/sherpa_gpu_zh_probe.wav`

## 3) 中文 Kokoro（GPU）探测
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-gpu-sherpa-onnx-zh/scripts/run_gpu_kokoro_zh_probe.sh
CONTAINER=sm_robot_gpu_debug NUM_THREADS=4 tts-gpu-sherpa-onnx-zh/scripts/run_gpu_kokoro_zh_probe.sh "你好，这是 Jetson GPU Kokoro 中文测试。"
```

输出:
- `out/gpu_kokoro_probe_result.json`
- `logs/gpu_kokoro_probe.log`
- 若成功则输出 `out/sherpa_gpu_kokoro_zh.wav`
