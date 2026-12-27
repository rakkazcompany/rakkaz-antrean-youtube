#!/usr/bin/env python3
"""Transkrip faster-whisper model tiny -> SRT. Pakai: transkrip.py masuk.wav keluar.srt"""
import sys, os
from faster_whisper import WhisperModel

masuk, keluar = sys.argv[1], sys.argv[2]
model = WhisperModel("tiny", device="cpu", compute_type="int8")
segments, info = model.transcribe(masuk, language="id")
os.makedirs(os.path.dirname(keluar) or ".", exist_ok=True)
def cap(t):
    h, m, s = int(t // 3600), int(t % 3600 // 60), t % 60
    return f"{h:02d}:{m:02d}:{s:06.3f}".replace(".", ",")
with open(keluar, "w", encoding="utf-8") as f:
    for i, seg in enumerate(segments, 1):
        f.write(f"{i}\n{cap(seg.start)} --> {cap(seg.end)}\n{seg.text.strip()}\n\n")
print("bahasa", info.language, "->", keluar)
