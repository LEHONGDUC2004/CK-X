"""Local Piper worker. One subtitle per JSON line. Output is a base64 WAV."""
import base64
import io
import json
import re
import sys
import wave
from piper_tts import PiperVoice

voice = PiperVoice.load(".state/speech/vi_VN-vais1000-medium.onnx")
names = {"kubernetes":"cu bơ nét tít", "kubectl":"cu bê xi ti eo",
         "kubelet":"cu bờ lét", "api":"ây pi ai", "etcd":"ét xi đi",
         "yaml":"gia mồ", "cpu":"xi pi diu", "ip":"ai pi", "dns":"đi en ét"}
pattern = re.compile(r"\b(" + "|".join(names) + r")\b", re.I)
for line in sys.stdin.buffer:
    try:
        text = pattern.sub(lambda m: names[m[0].lower()], json.loads(line))
        buf = io.BytesIO()
        with wave.open(buf, "wb") as wav:
            voice.synthesize_wav(text, wav)
        print(base64.b64encode(buf.getvalue()).decode("ascii"), flush=True)
    except Exception:
        print("", flush=True)
