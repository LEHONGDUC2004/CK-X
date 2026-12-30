# Natural Vietnamese-English narration powered by VieNeu-TTS (ONNX INT8) with Piper fallback.
import base64
import io
import json
import os
import re
import sys
import wave
from functools import lru_cache
from pathlib import Path

# Redirect any stray library stdout logs away from our IPC pipe.
_REAL_OUT = sys.stdout
sys.stdout = sys.stderr

# Use local HuggingFace cache offline when weights are already downloaded.
_HF_CACHE = Path.home() / ".cache" / "huggingface" / "hub" / "models--pnnbao-ump--VieNeu-TTS-v3-Turbo"
if _HF_CACHE.exists():
    os.environ.setdefault("HF_HUB_OFFLINE", "1")
os.environ.setdefault("HF_HUB_DISABLE_SYMLINKS_WARNING", "1")
os.environ.setdefault("HF_HUB_DISABLE_PROGRESS_BARS", "1")

VIENEU_VOICES = {
    "trucly": "Trúc Ly",
    "soft": "Trúc Ly",
    "thuydung": "Thùy Dung",
    "haidang": "Hải Đăng",
}

# VieNeu natively handles English-Vietnamese code-switching for normal words
# (node, pod, deployment, cluster, container, Kubernetes, ingress, service, ...).
# Only normalize tricky CLI commands and compound acronyms for clearer pronunciation.
VIENEU_TERMS = {
    "kubectl": "kube control",
    "kubeadm": "kube A D M",
    "kubelet": "kube-let",
    "kube-apiserver": "kube API server",
    "kube-api-server": "kube API server",
    "kube-proxy": "kube proxy",
    "kube-scheduler": "kube scheduler",
    "kube-controller-manager": "kube controller manager",
    "kubeconfig": "kube config",
    "etcd": "ét xi đi",
    "yaml": "ya-mồ",
    "yml": "ya-mồ",
    "crictl": "C R I control",
    "containerd": "container D",
    "coredns": "core DNS",
    "nginx": "engine X",
    "rbac": "R-back",
    "k8s": "Kubernetes",
    "k3s": "K three S",
    "replicaset": "replica set",
    "replicasets": "replica sets",
    "daemonset": "daemon set",
    "daemonsets": "daemon sets",
    "statefulset": "stateful set",
    "statefulsets": "stateful sets",
    "configmap": "config map",
    "configmaps": "config maps",
    "loadbalancer": "load balancer",
    "storageclass": "storage class",
    "nodeport": "node port",
    "clusterip": "cluster IP",
    "minikube": "mini kube",
    "cidr": "C I D R",
}
_VIENEU_RE = re.compile(
    r"(?<!\w)(?:" + "|".join(map(re.escape, sorted(VIENEU_TERMS, key=len, reverse=True))) + r")(?!\w)",
    re.I,
)

# --- Piper fallback configuration ---
PIPER_MODELS = {"soft": "female", "base": "vi_VN-vais1000-medium"}
PIPER_NAMES = {
    "kubernetes": "ku bơ nét tít",
    "kubectl": "kiu control",
    "kubeadm": "kiu ây đi em",
    "kubelet": "kiu lét",
    "etcd": "ét xi đi",
    "yaml": "ya mồ",
    "node": "nốt",
    "nodes": "nốt",
    "pod": "pót",
    "pods": "pót",
    "deployment": "đi ploi mần",
    "deployments": "đi ploi mần",
    "cluster": "clát tơ",
    "api": "ây pi ai",
    "cpu": "xi pi diu",
    "ip": "ai pi",
    "dns": "đi en ét",
}
_PIPER_RE = re.compile(
    r"(?<!\w)(?:" + "|".join(map(re.escape, sorted(PIPER_NAMES, key=len, reverse=True))) + r")(?!\w)",
    re.I,
)


@lru_cache(maxsize=1)
def _vieneu_engine():
    from vieneu import Vieneu

    return Vieneu(precision="int8")


@lru_cache(maxsize=2)
def _piper_model(kind):
    from piper_tts import PiperVoice

    model = Path(".state/speech") / (PIPER_MODELS.get(kind, PIPER_MODELS["base"]) + ".onnx")
    if not model.is_file() or not model.with_suffix(".onnx.json").is_file():
        model = model.parent / (PIPER_MODELS["base"] + ".onnx")
    return PiperVoice.load(str(model))


def _clean_text(text):
    text = re.sub(r"\s+", " ", text).strip()
    text = re.sub(r"^[-–—•]+\s*", "", text)
    return text


def prepare_vieneu(text):
    text = _clean_text(text)
    if not text:
        return ""
    return _VIENEU_RE.sub(lambda m: VIENEU_TERMS[m[0].lower()], text)


def _float_to_wav(audio, src_rate=48000, dst_rate=24000):
    import numpy as np

    arr = np.asarray(audio, dtype=np.float32).reshape(-1)
    if arr.size == 0:
        return b""
    rate = src_rate
    if dst_rate and dst_rate != src_rate:
        try:
            import soxr

            arr = soxr.resample(arr, src_rate, dst_rate)
            rate = dst_rate
        except Exception:
            rate = src_rate
    pcm = np.clip(arr, -1.0, 1.0)
    pcm16 = (pcm * 32767.0).astype(np.int16)
    buf = io.BytesIO()
    with wave.open(buf, "wb") as wav:
        wav.setparams((1, 2, rate, 0, "NONE", ""))
        wav.writeframes(pcm16.tobytes())
    return buf.getvalue()


def _synth_piper(text, style="base"):
    from piper_tts import SynthesisConfig

    voice = _piper_model("soft" if style == "soft" else "base")
    rate = voice.config.sample_rate
    config = None
    if style == "soft":
        config = SynthesisConfig(length_scale=1.06, noise_scale=0.55, noise_w_scale=0.70)
        rate = round(rate * 1.075)
    prepared = _PIPER_RE.sub(lambda m: PIPER_NAMES[m[0].lower()], _clean_text(text))
    buf = io.BytesIO()
    with wave.open(buf, "wb") as wav:
        wav.setparams((1, 2, rate, 0, "NONE", ""))
        for chunk in voice.synthesize(prepared, config):
            wav.writeframes(chunk.audio_int16_bytes)
    return buf.getvalue()


def synthesize(text, style="trucly"):
    if style == "warmup":
        _vieneu_engine()
        return b"OK"
    if style in VIENEU_VOICES:
        prepared = prepare_vieneu(text)
        if not prepared:
            return b""
        try:
            tts = _vieneu_engine()
            audio = tts.infer(
                prepared,
                voice=VIENEU_VOICES[style],
                denoise=False,
                temperature=0.65,
                apply_watermark=False,
            )
            src_rate = getattr(tts, "sample_rate", 48000) or 48000
            return _float_to_wav(audio, src_rate=src_rate, dst_rate=24000)
        except Exception:
            return _synth_piper(text, "soft")
    return _synth_piper(text, style)


if __name__ == "__main__":
    for line in sys.stdin.buffer:
        try:
            style, raw = json.loads(line)
            data = synthesize(raw, style)
            _REAL_OUT.write(base64.b64encode(data).decode("ascii") + "\n")
            _REAL_OUT.flush()
        except Exception:
            _REAL_OUT.write("\n")
            _REAL_OUT.flush()
