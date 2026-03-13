# Jetson Chinese TTS Test Only

This repository collects reproducible Chinese TTS experiments on Jetson.

## Included Experiments

- `tts-cpp-piper`: Piper C++ Chinese baseline
- `tts-cpp-sherpa-kokoro`: Sherpa ONNX + Kokoro CPU experiments
- `tts-cpp-kokoro-official`: Official Kokoro C++ experiments
- `tts-gpu-sherpa-onnx-zh`: Sherpa ONNX GPU Chinese experiments
- `tts-docker-piper-voices`: Docker-based Piper multi-voice benchmark
- `tts-python-piper`: Python-based Piper environment and benchmark
- `tts-cpp-piper-v2`: Piper v2 compatibility attempts for additional Chinese voices

## Main Guide

- Chinese reproducibility guide: `TTS_REPRO_GUIDE_CN.md`

## Notes

- Large binary assets and generated outputs are intentionally ignored in Git.
- Reproduction commands are documented in each subfolder `README_CN.md`.
