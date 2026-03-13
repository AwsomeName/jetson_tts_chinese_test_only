# Sherpa/Kokoro C++ ONNX 中文 TTS 试验

## 目标
- 在新目录中验证 C++ ONNX 中文 TTS 的其他路线
- 覆盖两条路线：
  - Sherpa + VITS (中文可落地)
  - Sherpa + Kokoro (中文可行性探测)

目录: `/home/nvidia/test-xinfer/test-melo/tts-cpp-sherpa-kokoro`

## 1) 环境准备
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-cpp-sherpa-kokoro/scripts/setup_sherpa_cpp_zh.sh
PROXY_HOST_PORT=192.168.8.25:10794 tts-cpp-sherpa-kokoro/scripts/setup_sherpa_cpp_zh.sh
```

该脚本会：
- 确保 `sm_robot_debug` 容器存在并可执行 `sherpa-onnx-offline-tts`
- 准备中文模型 `vits-melo-tts-zh_en` 到本目录 `models/`

## 2) Sherpa + VITS 中文压测
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-cpp-sherpa-kokoro/scripts/run_sherpa_vits_zh_bench.sh
RUNS=3 tts-cpp-sherpa-kokoro/scripts/run_sherpa_vits_zh_bench.sh "你好，这是 sherpa cpp 中文 vits 压测。"
```

输出：
- 每轮 wav: `out/sherpa_vits_zh_run*.wav`
- 每轮日志: `logs/sherpa_vits_zh_run*.log`
- 汇总: `out/sherpa_vits_zh_bench.json`

## 3) Sherpa + Kokoro 探测
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-cpp-sherpa-kokoro/scripts/run_sherpa_kokoro_probe.sh
tts-cpp-sherpa-kokoro/scripts/run_sherpa_kokoro_probe.sh "你好，这是 sherpa kokoro 中文可行性测试。"
```

输出：
- 探测结果: `out/sherpa_kokoro_probe.json`
- 探测日志: `logs/sherpa_kokoro_probe.log`

## 备注
- 该目录与 `tts-cpp-piper` 完全隔离，便于横向比较
- 若你要继续追求更低 RTF，可优先比较：
  - `tts-cpp-piper/out/zh_piper_rtf*.json`
  - `tts-cpp-sherpa-kokoro/out/sherpa_vits_zh_bench.json`
