# Piper C++ ONNX 中文 TTS 复刻说明

## 目标
- 在 Jetson ARM 设备上复刻一个本地离线、C++、ONNX 的中文 TTS 方案
- 输出可复现的安装流程、运行命令、RTF 测试口径

## 环境
- 系统: Ubuntu 20.04 (aarch64)
- 设备: Jetson (L4T R35.5.0)
- 代理: `192.168.8.25:10794`

## 目录结构
- 安装目录: `/home/nvidia/test-xinfer/test-melo/tts-cpp-piper`
- 关键脚本:
  - `scripts/install_piper_zh_cpp.sh`
  - `scripts/run_piper_zh_cpp.sh`

## 一键安装（可直接复刻）
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-cpp-piper/scripts/install_piper_zh_cpp.sh
PROXY_HOST_PORT=192.168.8.25:10794 tts-cpp-piper/scripts/install_piper_zh_cpp.sh
```

该脚本会完成：
- 下载 Piper ARM64 二进制包 `piper_linux_aarch64.tar.gz`
- 解压到 `tts-cpp-piper/bin/piper`
- 下载中文模型 `zh_CN-huayan-medium.onnx` 与配置 `zh_CN-huayan-medium.onnx.json`

## 运行（可直接复刻）
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-cpp-piper/scripts/run_piper_zh_cpp.sh
tts-cpp-piper/scripts/run_piper_zh_cpp.sh "你好，这是一个 cpp onnx 中文语音测试。"
```

输出文件：
- 音频: `tts-cpp-piper/out/zh_piper.wav`
- 指标: `tts-cpp-piper/out/zh_piper_rtf.json`

## RTF 口径
- 采用 Piper 日志中的推理口径:
  - `Real-time factor: X (infer=Y sec, audio=Z sec)`
- 其中:
  - `inference_rtf = Y / Z`
  - 不包含模型下载，不包含额外外层脚本计时

## 已测结果摘要
- 常规模式下，中文 medium 模型大致在 `RTF 3.4 ~ 4.1`
- 切换 Jetson `MAXN` 后，复测约 `RTF 1.25 ~ 1.51`

## Jetson 性能模式建议
```bash
nvpmodel -q
sudo nvpmodel -m 0
sudo jetson_clocks
nvpmodel -q
sudo jetson_clocks --show
```

## 常见问题
- `pthread_setaffinity_np failed`:
  - 常见于 ORT 在线程绑核时的提示，通常不影响最终结果
- `Protobuf parsing failed`:
  - 一般是模型与当前运行时版本不兼容（例如某些 x_low 版本）
