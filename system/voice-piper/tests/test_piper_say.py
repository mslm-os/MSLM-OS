#!/usr/bin/env python3
"""Tests that need no espeak-ng binary: the phonemizer is replaced by Piper's own bridge (test only; the runner itself never imports piper).
Needs the six voices in MSLM_TEST_VOICES (default /tmp/pv) and `pip install piper-tts` for the test only."""
import importlib.util, json, os, sys, wave, hashlib
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.dirname(H)
spec = importlib.util.spec_from_file_location('say', os.path.join(R, 'mslm-piper-say.py')); say = importlib.util.module_from_spec(spec); spec.loader.exec_module(say)
from piper import espeakbridge
from piper.phoneme_ids import phonemes_to_ids
import unicodedata
V = os.environ.get('MSLM_TEST_VOICES', '/tmp/pv'); pins = json.load(open(os.path.join(R, 'voices.json')))
T = {'en': 'Welcome back Sara', 'fr': 'Bon retour Sara', 'es': 'Bienvenido de nuevo Sara', 'de': 'Willkommen zurück Sara', 'pt': 'Bem vindo de volta Sara', 'fa': 'خوش آمدی سارا'}
import piper
espeakbridge.initialize(os.path.join(os.path.dirname(piper.__file__), 'espeak-ng-data'))
def bridge(voice, text):
    espeakbridge.set_voice(voice)
    return [p for p, term, eos in espeakbridge.get_phonemes(text)]
fails = 0
for lang, text in T.items():
    p = pins[lang]; cfg = json.load(open(f"{V}/{p['voice']}.onnx.json"))
    got = say.to_ids(bridge(cfg['espeak']['voice'], text), cfg['phoneme_id_map'])
    ph = []
    for c in bridge(cfg['espeak']['voice'], text): ph += list(unicodedata.normalize('NFD', c))
    ref = phonemes_to_ids(ph, cfg['phoneme_id_map'])
    same = got == ref
    pcm, rate = say.synth(V, p, text, phonemizer=lambda v, t: bridge(v, t))
    dur = len(pcm) / 2 / rate
    ok = same and 0.8 < dur < 6
    fails += not ok
    print(lang, 'ids match piper:', same, 'dur %.2fs' % dur, 'OK' if ok else 'FAIL')
    say.write_wav(f'/tmp/pp_{lang}.wav', pcm, rate)
# pins match files on disk
for lang, p in pins.items():
    h = hashlib.sha256(open(f"{V}/{p['voice']}.onnx", 'rb').read()).hexdigest()
    ok = h == p['onnx_sha256']; fails += not ok; print(lang, 'sha256 pin matches file:', ok)
# failure path: missing model dir must exit non-zero, no wav
rc = say.main(['--lang', 'fr', '--out', '/tmp/pp_none.wav', 'x'])
rc2 = say.main(['--bogus'])
fails += not (rc2 != 0); print('missing model -> rc', rc, 'OK' if rc != 0 and not os.path.exists('/tmp/pp_none.wav') else 'FAIL')
fails += not (rc != 0)
sys.exit(1 if fails else 0)
