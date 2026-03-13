import json
import pathlib
import time
import wave

from piper.voice import PiperVoice

ROOT = pathlib.Path("/work/tts-python-piper")
DEFAULT_TEXT = "你好，这是 Python Piper 中文音色测试。"
PINYIN_TEXT = "ni3 hao3 ， zhe4 shi4 Python Piper zhong1 wen2 yin1 se4 ce4 shi4 。"
VOICES = ["huayan", "chaowen", "xiao_ya"]

ROOT.joinpath("out").mkdir(parents=True, exist_ok=True)
ROOT.joinpath("logs").mkdir(parents=True, exist_ok=True)

rows = []
for voice_name in VOICES:
    model = pathlib.Path(f"/work/tts-cpp-piper/models/zh_CN-{voice_name}-medium.onnx")
    config = pathlib.Path(f"/work/tts-cpp-piper/models/zh_CN-{voice_name}-medium.onnx.json")
    wav_path = ROOT / "out" / f"py_{voice_name}.wav"

    start = time.perf_counter()
    ok = True
    err = None
    total_samples = 0
    sample_rate = 22050

    text = DEFAULT_TEXT
    if voice_name in {"chaowen", "xiao_ya"}:
        text = PINYIN_TEXT

    try:
        voice = PiperVoice.load(model_path=model, config_path=config, use_cuda=False)
        sample_rate = voice.config.sample_rate
        with wave.open(str(wav_path), "wb") as wf:
            wf.setnchannels(1)
            wf.setsampwidth(2)
            wf.setframerate(sample_rate)
            for chunk in voice.synthesize(text):
                wf.writeframes(chunk.audio_int16_bytes)
                total_samples += len(chunk.audio_int16_bytes) // 2
    except Exception as e:
        ok = False
        err = repr(e)

    infer_seconds = time.perf_counter() - start
    audio_seconds = (total_samples / sample_rate) if sample_rate else 0.0
    rtf = (infer_seconds / audio_seconds) if ok and audio_seconds > 0 else None

    rows.append(
        {
            "voice": voice_name,
            "text": text,
            "success": ok,
            "error": err,
            "infer_seconds": infer_seconds,
            "audio_seconds": audio_seconds,
            "inference_rtf": rtf,
            "wav_path": str(wav_path),
        }
    )

summary = {"default_text": DEFAULT_TEXT, "pinyin_text": PINYIN_TEXT, "voices": rows}
out_path = ROOT / "out" / "python_piper_voices_bench.json"
out_path.write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
print(json.dumps(summary, ensure_ascii=False, indent=2))
