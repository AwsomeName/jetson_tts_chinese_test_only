# 官方 Kokoro C++ ONNX 中文试验

目录: `/home/nvidia/test-xinfer/test-melo/tts-cpp-kokoro-official`

## 1) 安装模型与准备环境
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-cpp-kokoro-official/scripts/setup_kokoro_official_cpp.sh
PROXY_HOST_PORT=192.168.8.25:10794 tts-cpp-kokoro-official/scripts/setup_kokoro_official_cpp.sh
```

## 2) 中文可行性探测
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-cpp-kokoro-official/scripts/run_kokoro_official_cpp_probe.sh
tts-cpp-kokoro-official/scripts/run_kokoro_official_cpp_probe.sh "你好，这是官方 kokoro cpp onnx 中文探测。"
```

可选参数（建议）:
```bash
NUM_THREADS=6 tts-cpp-kokoro-official/scripts/run_kokoro_official_cpp_probe.sh "你好，这是官方 kokoro cpp onnx 中文探测。"
```

输出:
- `out/kokoro_official_probe.json`
- `logs/kokoro_official_probe.log`
- 若成功则输出 `out/kokoro_official_probe.wav`
