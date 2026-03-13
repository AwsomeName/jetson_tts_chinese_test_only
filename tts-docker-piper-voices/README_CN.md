# Docker 方式测试 Piper 中文其他音色

目录: `/home/nvidia/test-xinfer/test-melo/tts-docker-piper-voices`

## 1) 运行音色测试
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-docker-piper-voices/scripts/run_docker_piper_voices.sh
CONTAINER=sm_robot_gpu_debug \
  tts-docker-piper-voices/scripts/run_docker_piper_voices.sh "你好，这是 Docker Piper 中文音色测试。"
```

可选参数：
- `VOICES=huayan,chaowen,xiao_ya`（默认）
- `CONTAINER=sm_robot_gpu_debug`

## 2) 输出
- 汇总：`out/docker_piper_voices_bench.json`
- 音频：`out/zh_<voice>.wav`
- 日志：`logs/zh_<voice>.log`

## 3) 口径
- `inference_rtf = infer_seconds / audio_seconds`
- `RTF < 1` 快于实时，`RTF > 1` 慢于实时
