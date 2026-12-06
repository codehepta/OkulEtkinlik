"""Motivasyon seslendirmesi (partiler 101, 104, 105, 108; 131 satır): onaylı sesleri −18 LUFS, mono 24 kHz
Ogg Vorbis olarak assets/audio/voice altına koyar ve docs/assets/voice-provenance.jsonl kaydını yazar.
Sahip 2026-12-07'de hepsini onayladı: tek adaylılar (uzun) ve son gruptaki önerilen adaylar (kisa).
Yerleştirmeden sonra: uv run tools/ttsgen/denoise_voices.py <anahtarlar> (uğultu temizliği)."""
import json, hashlib, subprocess
from pathlib import Path
import numpy as np, soundfile as sf
REPO = Path(__file__).resolve().parents[2]
B = Path("/Users/codehepta/Projects/OkulEtkinlik/build")
G = B / "audio/voice_motivasyon"
VOICES = json.load(open(B / "ttsgen/voices_repo.json"))
def sha(p): return hashlib.sha256(open(p, "rb").read()).hexdigest()[:16]
REFHASH = {k: sha(v["ref"]) for k, v in VOICES.items()}
picks = {}
for d in ("uzun", "kisa"):
    for x in json.load(open(G / d / "meta.json")):
        if x.get("chosen"): picks[x["key"]] = (G / d / x["final"], x, d)
scope = {x["key"] for x in json.load(open(B / "audio/voice_motivasyon_uzun.json")) + json.load(open(B / "audio/voice_motivasyon_kisa.json"))}
missing = sorted(scope - set(picks)); assert not missing, missing
prov = []
for k in sorted(scope):
    src, x, d = picks[k]
    raw = subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-i", str(src), "-af", "loudnorm=I=-18:TP=-1.5:LRA=11",
                          "-ar", "24000", "-ac", "1", "-f", "f32le", "-"], capture_output=True, check=True).stdout
    w = np.frombuffer(raw, np.float32)
    dst = REPO / "assets/audio/voice" / ("/".join(k.split(".")[1:]) + ".ogg"); dst.parent.mkdir(parents=True, exist_ok=True)
    with sf.SoundFile(dst, "w", 24000, 1, format="OGG", subtype="VORBIS", compression_level=1.0) as f:
        for i in range(0, len(w), 16384): f.write(w[i:i + 16384])
    prov.append({"key": k, "file": str(dst.relative_to(REPO)), "text": x["text"], "spoken": x["say"], "speaker": x["speaker"],
                 "model": "openbmb/VoxCPM2", "model_license": "Apache-2.0", "runtime": "voxcpm 2.0.3 (MPS)", "seed": x["seed"],
                 "cfg_value": 2.0, "inference_timesteps": 10, "reference_voice": Path(VOICES[x["speaker"]]["ref"]).name,
                 "reference_sha256_16": REFHASH[x["speaker"]], "carrier_crop": bool(x.get("carrier") or x.get("crop_words")),
                 "whisper_heard": x.get("heard", ""), "selected_by": "sahip (hepsi onaylı)" if d == "uzun" else "sahip (önerilen aday)",
                 "date": "2026-12-07"})
P = REPO / "docs/assets/voice-provenance.jsonl"
old = [l for l in open(P) if json.loads(l)["key"] not in scope]
with open(P, "w") as fo:
    fo.writelines(old)
    for p in prov: fo.write(json.dumps(p, ensure_ascii=False) + "\n")
print("yerleşti:", len(prov), "ses | kayıt toplamı:", len(old) + len(prov))
