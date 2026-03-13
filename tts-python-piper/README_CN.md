# Python 环境 Piper 中文音色推理试验

目录: `/home/nvidia/test-xinfer/test-melo/tts-python-piper`

## 1) 构建 Python 推理环境（Docker 内）
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-python-piper/scripts/setup_python_piper_env.sh
CONTAINER=sm_robot_gpu_debug PROXY_HOST_PORT=192.168.8.25:10794 \
  tts-python-piper/scripts/setup_python_piper_env.sh
```

## 2) 运行多音色推理并输出实时率
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-python-piper/scripts/run_python_piper_voices.sh
CONTAINER=sm_robot_gpu_debug tts-python-piper/scripts/run_python_piper_voices.sh
```

输出：
- 汇总结果：`out/python_piper_voices_bench.json`
- 音频文件：`out/py_<voice>.wav`
- 运行日志：`logs/run_python_piper_voices.log`

说明：
- `huayan` 使用中文文本
- `chaowen/xiao_ya` 默认使用拼音文本进行推理验证
