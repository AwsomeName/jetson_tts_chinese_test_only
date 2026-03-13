# Piper 新版兼容音色尝试（chaowen/xiao_ya）

目录: `/home/nvidia/test-xinfer/test-melo/tts-cpp-piper-v2`

## 1) 构建最新版 Piper
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-cpp-piper-v2/scripts/build_piper_v2_cpp.sh
CONTAINER=sm_robot_gpu_debug PROXY_HOST_PORT=192.168.8.25:10794 \
  tts-cpp-piper-v2/scripts/build_piper_v2_cpp.sh
```

## 2) 测试指定中文音色
```bash
cd /home/nvidia/test-xinfer/test-melo
chmod +x tts-cpp-piper-v2/scripts/run_piper_v2_zh_test.sh
CONTAINER=sm_robot_gpu_debug tts-cpp-piper-v2/scripts/run_piper_v2_zh_test.sh huayan "你好，这是 huayan 测试。"
CONTAINER=sm_robot_gpu_debug tts-cpp-piper-v2/scripts/run_piper_v2_zh_test.sh chaowen "你好，这是 chaowen 测试。"
CONTAINER=sm_robot_gpu_debug tts-cpp-piper-v2/scripts/run_piper_v2_zh_test.sh xiao_ya "你好，这是 xiao_ya 测试。"
```

## 3) 当前结果
- `huayan` 可以运行，示例可到 `RTF < 1`
- 已尝试在 C++ 侧加入 `phoneme_type=pinyin` 的兼容补丁
- `chaowen` 和 `xiao_ya` 仍未跑通，当前错误表现为 `std::bad_alloc`（推理阶段）
- 说明仅修复多字符音素映射仍不够，模型前端流程还有额外不兼容点
